# Class: percona::install
#
class percona::install {
  require percona::params

  $pkg_common     = $percona::params::pkg_common
  $pkg_client     = $percona::params::pkg_client
  $pkg_server     = $percona::params::pkg_server
  $config         = $percona::params::config
  $server         = $percona::params::server
  $client         = $percona::params::client
  $config_content = $percona::params::config_content
  $logdir         = $percona::params::logdir

  # Template variables — referenced as @<name> inside ERB templates
  $datadir        = $percona::params::datadir
  $socket         = $percona::params::socket
  $errorlog       = $percona::params::errorlog
  $pidfile        = $percona::params::pidfile
  $targetdir      = $percona::params::targetdir
  $user           = $percona::params::user
  $template       = $percona::params::template

  Package {
    require => Class['percona::preinstall'],
  }

  package { $pkg_common:
    ensure => 'installed',
  }

  file { $logdir:
    ensure => 'directory',
    owner  => 'mysql',
    group  => 'mysql',
    mode   => '0750',
  }

  file { $config:
    ensure  => 'present',
    content => $config_content ? {
      undef   => template($template),
      default => $config_content,
    },
  }

  if $client {
    package { $pkg_client:
      ensure  => 'installed',
      require => Package[$pkg_common],
    }
    Package[$pkg_client] -> File[$logdir]
  }

  if $server {
    package { $pkg_server:
      ensure  => 'installed',
      require => $client ? {
        true    => Package[$pkg_client],
        default => Package[$pkg_common],
      },
    }
    Package[$pkg_server] -> File[$logdir]
  }
}
