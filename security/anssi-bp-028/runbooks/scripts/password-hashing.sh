# The method for new passwords: yescrypt where it is the distribution's own, else SHA-512
if [ -e /etc/debian_version ]; then method=YESCRYPT; else method=SHA512; fi
exec sh -e scripts/set-key.sh /etc/login.defs ENCRYPT_METHOD "$method" ' '
