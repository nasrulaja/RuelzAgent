SKIPUNZIP=0

ui_print "- RuelzAgent installer"
ui_print "- Setting permissions"

set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/bin/agentd 0 0 0755
set_perm $MODPATH/service.sh 0 0 0755

if [ -f "$MODPATH/apk/aiagent-app.apk" ]; then
  ui_print "- Installing RuelzAgent app..."
  pm install -r "$MODPATH/apk/aiagent-app.apk" 2>/dev/null
  sleep 2
  pm grant com.ruelz.agent android.permission.POST_NOTIFICATIONS 2>/dev/null
  appops set com.ruelz.agent START_FOREGROUND allow 2>/dev/null
  appops set com.ruelz.agent POST_NOTIFICATION allow 2>/dev/null
  ui_print "- App ready (notif bisa ditekan)"
fi

ui_print "- Done. Reboot, then tap the 'RuelzAgent' notification."
ui_print "- Edit config.json to add your API key."