#!/system/bin/sh
MODDIR=${0%/*}
DATA=/data/adb/aiagent
mkdir -p "$DATA"

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 5

# Pastikan app 'RuelzAgent' boleh posting notif (bisa ke-reset setelah reinstall)
pm grant com.ruelz.agent android.permission.POST_NOTIFICATIONS 2>/dev/null
appops set com.ruelz.agent START_FOREGROUND allow 2>/dev/null
appops set com.ruelz.agent POST_NOTIFICATION allow 2>/dev/null

pkill -f "$MODDIR/bin/agentd" 2>/dev/null

"$MODDIR/bin/agentd" -moddir "$MODDIR" -home "$DATA" >>"$DATA/agentd.log" 2>&1 &

# Backup: pastikan notif app 'RuelzAgent' (com.ruelz.agent) muncul.
# Pake 'am start ... boot' (bukan startservice) karena startservice
# diblok sistem saat app di background, sedangkan activity boleh.
sleep 2
am start -n com.ruelz.agent/.MainActivity --es url http://127.0.0.1:8787 --ez boot true >/dev/null 2>&1