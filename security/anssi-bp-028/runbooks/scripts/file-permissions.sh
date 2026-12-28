# file-permissions.sh PATH GROUPS MODE
# Owner root, one of GROUPS (the first one if none), no permission beyond MODE.
# PATH may hold wildcards.
for file in $1; do
  [ -e "$file" ] || continue
  chown root "$file"
  group=$(stat -L -c %G "$file")
  case " $2 " in
    *" $group "*) ;;
    *) chgrp "${2%% *}" "$file" ;;
  esac
  mode=$(stat -L -c %a "$file")
  chmod "$(printf '%04o' $((0$mode & 0$3)))" "$file"
done
