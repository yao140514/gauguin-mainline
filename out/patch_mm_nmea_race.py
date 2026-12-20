#!/usr/bin/env python3
# 修补 ModemManager 1.23.4 mm-shared-qmi.c 中 LOC 指示竞态：
# 原代码在 response 回调里才 connect("get-nmea-types"/"set-nmea-types")，
# 但该 modem 的 indication 会先于 response 到达（快 0.1ms），导致指示丢失 → 10s 超时。
# 本补丁：请求前先 connect；用状态标志等 response 与 indication 都到齐后再继续。
import sys, shutil, time

path = sys.argv[1] if len(sys.argv) > 1 else '/home/yao14/gauguin/tmp/mm-src/src/mm-shared-qmi.c'
src = open(path, 'r', encoding='utf-8').read()
if 'MM_PATCH_NMEA_RACE_V1' in src:
    print('already patched'); sys.exit(0)

start = src.find('typedef struct {\n    QmiClientLoc *client;\n    guint         timeout_id;\n    gulong        indication_id;\n} SetupRequiredNmeaTracesContext;')
if start < 0:
    print('ERROR: start marker not found'); sys.exit(1)
end_marker = '''    g_task_return_new_error (task, MM_CORE_ERROR, MM_CORE_ERROR_FAILED,
                             "Couldn't find any PDS/LOC client");
    g_object_unref (task);
}
'''
end = src.find(end_marker, start)
if end < 0:
    print('ERROR: end marker not found'); sys.exit(1)
end += len(end_marker)

new_block = r'''/* MM_PATCH_NMEA_RACE_V1: connect indications before sending requests */
typedef struct {
    QmiClientLoc *client;
    guint         timeout_id;
    gulong        indication_id;
    gboolean      get_resp_ok;
    gboolean      get_ind_done;
    QmiLocIndicationStatus get_ind_status;
    QmiLocNmeaType get_ind_types;
    gboolean      set_resp_ok;
    gboolean      set_ind_done;
    QmiLocIndicationStatus set_ind_status;
} SetupRequiredNmeaTracesContext;

static void
setup_required_nmea_traces_cleanup_action (SetupRequiredNmeaTracesContext *ctx)
{
    if (ctx->indication_id) {
        g_signal_handler_disconnect (ctx->client, ctx->indication_id);
        ctx->indication_id = 0;
    }
    if (ctx->timeout_id) {
        g_source_remove (ctx->timeout_id);
        ctx->timeout_id = 0;
    }
}

static void
setup_required_nmea_traces_context_free (SetupRequiredNmeaTracesContext *ctx)
{
    setup_required_nmea_traces_cleanup_action (ctx);
    g_clear_object (&ctx->client);
    g_slice_free (SetupRequiredNmeaTracesContext, ctx);
}

static gboolean
setup_required_nmea_traces_finish (MMSharedQmi   *self,
                                   GAsyncResult  *res,
                                   GError       **error)
{
    return g_task_propagate_boolean (G_TASK (res), error);
}

static gboolean
setup_required_nmea_traces_timeout (GTask *task)
{
    SetupRequiredNmeaTracesContext *ctx;

    ctx = g_task_get_task_data (task);
    g_assert (ctx->timeout_id);
    ctx->timeout_id = 0;
    setup_required_nmea_traces_cleanup_action (ctx);

    g_task_return_new_error (task, MM_CORE_ERROR, MM_CORE_ERROR_ABORTED,
                             "Operation timed out");
    g_object_unref (task);
    return G_SOURCE_REMOVE;
}

static void setup_required_nmea_traces_get_done (GTask *task);
static void setup_required_nmea_traces_set_done (GTask *task);

static void
loc_set_nmea_types_indication_cb (QmiClientLoc                       *client,
                                  QmiIndicationLocSetNmeaTypesOutput *output,
                                  GTask                              *task)
{
    SetupRequiredNmeaTracesContext *ctx;
    QmiLocIndicationStatus          status = QMI_LOC_INDICATION_STATUS_GENERAL_FAILURE;

    ctx = g_task_get_task_data (task);
    if (!ctx)
        return;
    if (!qmi_indication_loc_set_nmea_types_output_get_indication_status (output, &status, NULL))
        status = QMI_LOC_INDICATION_STATUS_GENERAL_FAILURE;
    ctx->set_ind_status = status;
    ctx->set_ind_done = TRUE;
    setup_required_nmea_traces_set_done (task);
}

static void
loc_set_nmea_types_ready (QmiClientLoc *client,
                          GAsyncResult *res,
                          GTask        *task)
{
    SetupRequiredNmeaTracesContext             *ctx;
    GError                                     *error = NULL;
    g_autoptr(QmiMessageLocSetNmeaTypesOutput)  output = NULL;

    output = qmi_client_loc_set_nmea_types_finish (client, res, &error);
    ctx = g_task_get_task_data (task);
    if (!ctx)
        return;
    if (!output || !qmi_message_loc_set_nmea_types_output_get_result (output, &error)) {
        setup_required_nmea_traces_cleanup_action (ctx);
        g_task_return_error (task, error);
        g_object_unref (task);
        return;
    }
    ctx->set_resp_ok = TRUE;
    setup_required_nmea_traces_set_done (task);
}

static void
setup_required_nmea_traces_set_done (GTask *task)
{
    SetupRequiredNmeaTracesContext *ctx;
    GError                         *error = NULL;

    ctx = g_task_get_task_data (task);
    if (!ctx || !ctx->set_resp_ok)
        return;
    if (!ctx->set_ind_done) {
        if (!ctx->timeout_id)
            ctx->timeout_id = g_timeout_add_seconds (10,
                                                     (GSourceFunc)setup_required_nmea_traces_timeout,
                                                     task);
        return;
    }

    setup_required_nmea_traces_cleanup_action (ctx);
    if (!mm_error_from_qmi_loc_indication_status (ctx->set_ind_status, &error))
        g_task_return_error (task, error);
    else
        g_task_return_boolean (task, TRUE);
    g_object_unref (task);
}

static void
loc_get_nmea_types_indication_cb (QmiClientLoc                       *client,
                                  QmiIndicationLocGetNmeaTypesOutput *output,
                                  GTask                              *task)
{
    SetupRequiredNmeaTracesContext *ctx;
    QmiLocIndicationStatus          status = QMI_LOC_INDICATION_STATUS_GENERAL_FAILURE;
    QmiLocNmeaType                  types = 0;

    ctx = g_task_get_task_data (task);
    if (!ctx)
        return;
    if (!qmi_indication_loc_get_nmea_types_output_get_indication_status (output, &status, NULL))
        status = QMI_LOC_INDICATION_STATUS_GENERAL_FAILURE;
    qmi_indication_loc_get_nmea_types_output_get_nmea_types (output, &types, NULL);
    ctx->get_ind_status = status;
    ctx->get_ind_types = types;
    ctx->get_ind_done = TRUE;
    setup_required_nmea_traces_get_done (task);
}

static void
loc_get_nmea_types_ready (QmiClientLoc *client,
                          GAsyncResult *res,
                          GTask        *task)
{
    SetupRequiredNmeaTracesContext             *ctx;
    GError                                     *error = NULL;
    g_autoptr(QmiMessageLocGetNmeaTypesOutput)  output = NULL;

    output = qmi_client_loc_get_nmea_types_finish (client, res, &error);
    ctx = g_task_get_task_data (task);
    if (!ctx)
        return;
    if (!output || !qmi_message_loc_get_nmea_types_output_get_result (output, &error)) {
        setup_required_nmea_traces_cleanup_action (ctx);
        g_task_return_error (task, error);
        g_object_unref (task);
        return;
    }
    ctx->get_resp_ok = TRUE;
    setup_required_nmea_traces_get_done (task);
}

static void
setup_required_nmea_traces_get_done (GTask *task)
{
    SetupRequiredNmeaTracesContext            *ctx;
    QmiLocNmeaType                             desired_nmea_types_mask = (QMI_LOC_NMEA_TYPE_GGA | QMI_LOC_NMEA_TYPE_GSA | QMI_LOC_NMEA_TYPE_GSV);
    GError                                    *error = NULL;
    g_autoptr(QmiMessageLocSetNmeaTypesInput)  input = NULL;

    ctx = g_task_get_task_data (task);
    if (!ctx || !ctx->get_resp_ok)
        return;
    if (!ctx->get_ind_done) {
        if (!ctx->timeout_id)
            ctx->timeout_id = g_timeout_add_seconds (10,
                                                     (GSourceFunc)setup_required_nmea_traces_timeout,
                                                     task);
        return;
    }

    setup_required_nmea_traces_cleanup_action (ctx);

    if (!mm_error_from_qmi_loc_indication_status (ctx->get_ind_status, &error)) {
        g_task_return_error (task, error);
        g_object_unref (task);
        return;
    }

    /* If the configured NMEA types already include GGA, GSV and GSA, we're fine. */
    if ((ctx->get_ind_types & desired_nmea_types_mask) == desired_nmea_types_mask) {
        g_task_return_boolean (task, TRUE);
        g_object_unref (task);
        return;
    }

    /* 需要 set：先 connect indication 再发请求 */
    ctx->set_resp_ok = FALSE;
    ctx->set_ind_done = FALSE;
    ctx->indication_id = g_signal_connect (ctx->client,
                                           "set-nmea-types",
                                           G_CALLBACK (loc_set_nmea_types_indication_cb),
                                           task);
    input = qmi_message_loc_set_nmea_types_input_new ();
    qmi_message_loc_set_nmea_types_input_set_nmea_types (input, (ctx->get_ind_types | desired_nmea_types_mask), NULL);
    qmi_client_loc_set_nmea_types (ctx->client,
                                   input,
                                   10,
                                   NULL,
                                   (GAsyncReadyCallback)loc_set_nmea_types_ready,
                                   task);
}

static void
setup_required_nmea_traces (MMSharedQmi         *self,
                            GAsyncReadyCallback  callback,
                            gpointer             user_data)
{
    QmiClient *client;
    GTask     *task;

    task = g_task_new (self, NULL, callback, user_data);

    /* If using PDS, no further setup required */
    client = mm_shared_qmi_peek_client (MM_SHARED_QMI (self),
                                        QMI_SERVICE_PDS,
                                        MM_PORT_QMI_FLAG_DEFAULT,
                                        NULL);
    if (client) {
        g_task_return_boolean (task, TRUE);
        g_object_unref (task);
        return;
    }

    /* Otherwise LOC */
    client = mm_shared_qmi_peek_client (MM_SHARED_QMI (self),
                                        QMI_SERVICE_LOC,
                                        MM_PORT_QMI_FLAG_DEFAULT,
                                        NULL);
    if (client) {
        SetupRequiredNmeaTracesContext *ctx;

        ctx = g_slice_new0 (SetupRequiredNmeaTracesContext);
        ctx->client = QMI_CLIENT_LOC (g_object_ref (client));
        g_task_set_task_data (task, ctx, (GDestroyNotify)setup_required_nmea_traces_context_free);

        /* 竞态修复：先连接 indication 信号，再发请求 */
        ctx->indication_id = g_signal_connect (ctx->client,
                                               "get-nmea-types",
                                               G_CALLBACK (loc_get_nmea_types_indication_cb),
                                               task);
        qmi_client_loc_get_nmea_types (ctx->client,
                                       NULL,
                                       10,
                                       NULL,
                                       (GAsyncReadyCallback)loc_get_nmea_types_ready,
                                       task);
        return;
    }

    g_task_return_new_error (task, MM_CORE_ERROR, MM_CORE_ERROR_FAILED,
                             "Couldn't find any PDS/LOC client");
    g_object_unref (task);
}
'''

# 备份（用户规则：写前备份）
bak = path + '.bak-nmea-race'
shutil.copy2(path, bak)
new_src = src[:start] + new_block + src[end:]
open(path, 'w', encoding='utf-8').write(new_src)
print('patched OK: %d bytes -> %d bytes (backup: %s)' % (len(src), len(new_src), bak))
