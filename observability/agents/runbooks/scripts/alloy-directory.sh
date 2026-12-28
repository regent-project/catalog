# Alloy reads every *.alloy file of /etc/alloy
file=/etc/default/alloy
if [ -e /etc/sysconfig/alloy ]; then file=/etc/sysconfig/alloy; fi
sh -e scripts/set-key.sh "$file" CONFIG_FILE '"/etc/alloy"' '='
systemctl try-restart alloy
