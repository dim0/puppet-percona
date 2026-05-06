# Class: percona::config::server
#
class percona::config::server {
  require percona::params

  if $percona::params::server {
    $confdir = $percona::params::confdir

    File {
      owner   => $percona::params::user,
      group   => $percona::params::group,
      require => Class['percona::install'],
    }

    if $confdir {
      file { $confdir:
        ensure => 'directory',
      }
    }
  }
}
