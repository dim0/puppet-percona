# Class: percona::preinstall
#
# Configures the Percona package repository before installation.
# Debian/Ubuntu: adds apt source + GPG key via puppetlabs/apt.
# RedHat family:  installs the percona-release RPM which manages repo config.
#
class percona::preinstall {
  require percona::params

  case $facts['os']['family'] {
    'Debian': {
      # Percona's current apt signing key (4D1BB29D63D98E422B2113B19334A25F8507EFA5)
      apt::key { 'percona':
        id     => '4D1BB29D63D98E422B2113B19334A25F8507EFA5',
        server => 'keyserver.ubuntu.com',
      }

      apt::source { 'percona':
        location => 'https://repo.percona.com/apt',
        release  => $facts['os']['distro']['codename'],
        repos    => 'main',
        require  => Apt::Key['percona'],
        notify   => Class['apt::update'],
      }

      class { 'apt::update': }
    }

    'RedHat': {
      # percona-release configures all Percona repos and GPG keys
      package { 'percona-release':
        ensure   => 'installed',
        source   => 'https://repo.percona.com/yum/percona-release-latest.noarch.rpm',
        provider => 'rpm',
      }
    }

    default: {
      fail("Operating system family '${facts['os']['family']}' is not supported.")
    }
  }
}
