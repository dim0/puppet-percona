# Class: percona::config::client
#
class percona::config::client {
  require percona::params

  if $percona::params::client {
    File {
      owner   => $percona::params::user,
      group   => $percona::params::group,
      notify  => Service[$percona::params::service],
      require => Class['percona::install'],
    }
  }
}
