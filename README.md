# puppet-percona

Puppet module to install and manage **Percona Server for MySQL 8.0+** on
Debian/Ubuntu and RHEL-family systems (CentOS, Rocky Linux, AlmaLinux).

Legacy 5.x versions are still supported for backwards compatibility, but
8.0 is the default and recommended version.

## Requirements

| Dependency | Version |
|---|---|
| Puppet | >= 7.0 < 9.0 |
| [puppetlabs/apt](https://forge.puppet.com/modules/puppetlabs/apt) | >= 8.0 (Debian/Ubuntu only) |
| [puppetlabs/stdlib](https://forge.puppet.com/modules/puppetlabs/stdlib) | >= 8.0 |

## Quick start

### Client only (default)

```puppet
include percona
```

### Client and server

```puppet
class { 'percona::params':
  server => true,
}
include percona
```

### Specific version

```puppet
class { 'percona::params':
  server           => true,
  percona_version  => '8.4',   # or '8.0', '5.7', etc.
  mysqlbufferpool  => '512M',
}
include percona
```

## Parameters (`percona::params`)

| Parameter | Default | Description |
|---|---|---|
| `percona_version` | `'8.0'` | Percona Server version to install |
| `client` | `true` | Install the client package |
| `server` | `false` | Install the server package |
| `config_template` | `undef` | Override the default config ERB template |
| `config_content` | `undef` | Override the config file with raw content |
| `user` | `'mysql'` | OS user for MySQL files |
| `group` | `'mysql'` | OS group for MySQL files |
| `logdir` | `'/var/log/percona'` | Directory for Percona-specific log files |
| `datadir` | `'/var/lib/mysql'` | MySQL data directory |
| `targetdir` | `'/data/backups/mysql/'` | XtraBackup target directory |
| `mysqlbufferpool` | `'150M'` | `innodb_buffer_pool_size` value |
| `admin_password` | `undef` | MySQL admin password (manage via Hiera) |

## Managing databases

```puppet
percona::database { 'myapp':
  ensure => present,
}
```

## Managing users and grants

```puppet
percona::rights { 'myapp user':
  user     => 'myapp',
  password => 'secret',
  database => 'myapp',
  host     => 'localhost',
  priv     => ['select_priv', 'insert_priv', 'update_priv', 'delete_priv'],
}
```

## Drop-in config fragments

```puppet
percona::conf { 'slow-query-log':
  content => "[mysqld]\nslow_query_log = ON\nlong_query_time = 2\n",
}
```

## Running the tests

```bash
gem install bundler
bundle install
bundle exec rake spec
```

## Supported platforms

- Debian 11 / 12
- Ubuntu 20.04 / 22.04 / 24.04
- CentOS / Rocky Linux / AlmaLinux 8 / 9
- RHEL 8 / 9
