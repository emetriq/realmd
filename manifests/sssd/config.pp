# == Class realmd::sssd::config
#
# This class is called from realmd for SSSD service configuration.
#
class realmd::sssd::config {

  if $realmd::manage_sssd_config {
    $_sssd_config = $::realmd::sssd_config

    if $facts['os']['name'] == 'Ubuntu' and versioncmp($facts['os']['release']['major'], '26') >= 0 {
      file { $::realmd::sssd_config_file:
        content => template('realmd/sssd.conf.erb'),
        owner   => 'root',
        group   => 'sssd',
        mode    => '0640',
        notify  => Exec['force_config_cache_rebuild'],
      }
    } else {
      file { $::realmd::sssd_config_file:
        content => template('realmd/sssd.conf.erb'),
        owner   => 'root',
        group   => 'root',
        mode    => '0600',
        notify  => Exec['force_config_cache_rebuild'],
      }
    }

    exec { 'force_config_cache_rebuild':
      path        => '/usr/bin:/usr/sbin:/bin',
      command     => "rm -f ${::realmd::sssd_config_cache_file}",
      refreshonly => true,
    }
  }

}
