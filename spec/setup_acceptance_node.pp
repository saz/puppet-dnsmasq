if $facts['os']['family'] == 'Debian' {
  # systemd-resolved binds port 53 on Ubuntu, which conflicts with dnsmasq.
  exec { 'stop and mask systemd-resolved':
    command => 'systemctl mask --now systemd-resolved.service; systemctl mask --now systemd-resolved.socket 2>/dev/null || true',
    path    => ['/usr/bin', '/bin'],
    unless  => 'systemctl is-enabled systemd-resolved.service 2>/dev/null | grep -q masked',
    onlyif  => 'test -e /lib/systemd/system/systemd-resolved.service || test -e /usr/lib/systemd/system/systemd-resolved.service',
  }
}
