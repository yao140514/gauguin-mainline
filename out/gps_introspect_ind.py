#!/usr/bin/env python3
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi

def show(cls, name):
    print('###', name)
    for m in dir(cls):
        if m.startswith('get_') and m != 'get_property' and m != 'get_data':
            try:
                doc = getattr(cls, m).__doc__ or ''
                print('  ', doc.strip().split('\n')[0])
            except Exception as e:
                print('  ', m, e)

show(Qmi.IndicationLocPositionReportOutput, 'IndicationLocPositionReportOutput')
show(Qmi.IndicationLocNmeaOutput, 'IndicationLocNmeaOutput')
show(Qmi.IndicationLocGnssSvInfoOutput, 'IndicationLocGnssSvInfoOutput')
show(Qmi.IndicationLocEngineStateOutput, 'IndicationLocEngineStateOutput')
print('LocSessionStatus:', Qmi.LocSessionStatus.__enum_values__)
print('LocEngineState:', Qmi.LocEngineState.__enum_values__)
print('done')
