# The first database of AIDE: the host as it is now becomes the reference
if command -v aideinit >/dev/null; then
  aideinit -y -f
else
  aide --init
  for new in /var/lib/aide/aide.db.new.gz /var/lib/aide/aide.db.new; do
    if [ -e "$new" ]; then
      case $new in
        *.gz) mv "$new" /var/lib/aide/aide.db.gz ;;
        *) mv "$new" /var/lib/aide/aide.db ;;
      esac
    fi
  done
fi
