#!/bin/bash
E=/home/yao14/gauguin/edk2-msm
echo "=== VolInfo / tools present ==="
ls $E/Common/edk2/BaseTools/Source/C/bin/ 2>/dev/null | head -20
which VolInfo 2>/dev/null
python3 -c "import uefi_firmware; print('uefi_firmware installed', uefi_firmware.__file__)" 2>&1 | head -2
echo "=== try pip install uefi_firmware via proxy ==="
export http_proxy=http://127.0.0.1:7897 https_proxy=http://127.0.0.1:7897
python3 -m pip --version 2>&1 | head -2
python3 -m pip install --quiet uefi_firmware 2>&1 | tail -3
python3 -c "import uefi_firmware; print('OK', uefi_firmware.__file__)" 2>&1 | head -2
echo VOLINFO_CHECK_DONE
