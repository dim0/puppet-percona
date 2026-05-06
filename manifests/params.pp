# Class: percona::params
#
# Central parameters for the percona module. Supports Percona Server for MySQL
# 8.0+ (current LTS) as well as legacy 5.x versions.
#
class percona::params (
  String           $percona_version  = '8.0',
  Boolean          $client           = true,
  Boolean          $server           = false,
  Optional[String] $config_template  = undef,
  Optional[String] $config_content   = undef,
  String           $user             = 'mysql',
  String           $group            = 'mysql',
  String           $logdir           = '/var/log/percona',
  String           $datadir          = '/var/lib/mysql',
  String           $targetdir        = '/data/backups/mysql/',
  String           $mysqlbufferpool  = '150M',
  Optional[String] $admin_password   = undef,
) {
  # Derive major version to select package naming scheme (8.0+ dropped suffixes)
  $major_version  = Integer($percona_version.split('\.')[0])
  $use_new_naming = $major_version >= 8

  case $facts['os']['family'] {
    'Debian': {
      $service  = 'mysql'
      $confdir  = '/etc/mysql'
      $config   = '/etc/mysql/my.cnf'
      $socket   = '/var/run/mysqld/mysqld.sock'
      $errorlog = '/var/log/mysql/error.log'
      $pidfile  = '/var/run/mysqld/mysqld.pid'

      $template = $config_template ? {
        undef   => 'percona/my.cnf.Debian.erb',
        default => $config_template,
      }

      if $use_new_naming {
        $pkg_client = 'percona-server-client'
        $pkg_server = 'percona-server-server'
        $pkg_common = ['percona-server-common', 'percona-toolkit']
      } else {
        $pkg_client = "percona-server-client-${percona_version}"
        $pkg_server = "percona-server-server-${percona_version}"
        $pkg_common = ['percona-toolkit', "percona-server-common-${percona_version}"]
      }
    }

    'RedHat': {
      $service  = 'mysqld'
      $confdir  = '/etc/my.cnf.d'
      $config   = '/etc/my.cnf'
      $socket   = '/var/lib/mysql/mysql.sock'
      $errorlog = '/var/log/mysqld.log'
      $pidfile  = '/var/run/mysqld/mysqld.pid'

      $template = $config_template ? {
        undef   => 'percona/my.cnf.RedHat.erb',
        default => $config_template,
      }

      if $use_new_naming {
        $pkg_client = 'percona-server-client'
        $pkg_server = 'percona-server-server'
        $pkg_common = ['percona-server-shared', 'percona-toolkit']
      } else {
        $pkg_version_short = $percona_version ? {
          '5.1'   => '51',
          '5.5'   => '55',
          '5.6'   => '56',
          '5.7'   => '57',
          default => regsubst($percona_version, '\.', '', 'G'),
        }
        $pkg_client = "Percona-Server-client-${pkg_version_short}"
        $pkg_server = "Percona-Server-server-${pkg_version_short}"
        $pkg_common = ["Percona-Server-shared-${pkg_version_short}", 'percona-toolkit']
      }
    }

    default: {
      fail("Operating system family '${facts['os']['family']}' is not supported.")
    }
  }
}
