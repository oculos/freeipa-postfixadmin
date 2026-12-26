#! /bin/bash
# Install/upgrade the plugin on ONE IPA server. Run as root on every IPA server (replica):
# the schema and permissions replicate, but plugin code and UI are local files.
set -u
cd "$(dirname "$0")"

PLUGINDIR=$(python3 -c 'import ipaserver.plugins, os; print(os.path.dirname(ipaserver.plugins.__file__))') || {
  echo "ipaserver python package not found - is this an IPA server?"; exit 1; }
echo "Installing into $PLUGINDIR"

cp config/70-postfixadmin.* /usr/share/ipa/updates/.
cp plugin/postfixadmin.py "$PLUGINDIR/"
mkdir -p /usr/share/ipa/ui/js/plugins/postfixadmin
cp ui/postfixadmin.js /usr/share/ipa/ui/js/plugins/postfixadmin/postfixadmin.js

ipa-ldap-updater --schema-file "/usr/share/ipa/updates/70-postfixadmin.ldif"
ipa-server-upgrade
ipactl start
# Only needed once per domain; harmless ("no modifications") when already set.
ipa config-mod --addattr=ipaUserObjectClasses=postfixMailBox 2>/dev/null || true
systemctl restart httpd
