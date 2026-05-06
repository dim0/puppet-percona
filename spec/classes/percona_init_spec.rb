require "#{File.join(File.dirname(__FILE__), '..', 'spec_helper.rb')}"

DEBIAN_FACTS = {
  os: {
    name:   'Debian',
    family: 'Debian',
    distro: { codename: 'bookworm' },
  },
  kernel: 'Linux',
}.freeze

CENTOS_FACTS = {
  os: {
    name:   'CentOS',
    family: 'RedHat',
  },
  kernel: 'Linux',
}.freeze

describe 'percona' do
  describe '[Debian] percona class w/o parameters' do
    let(:node)  { 'percona' }
    let(:facts) { DEBIAN_FACTS }

    it { is_expected.to contain_class('percona') }
    it { is_expected.to contain_class('percona::params') }
    it { is_expected.to contain_class('percona::preinstall') }
    it { is_expected.to contain_class('percona::install') }
    it { is_expected.to contain_class('percona::config') }
    it { is_expected.to contain_class('percona::config::client') }
    it { is_expected.to contain_class('percona::service') }
  end

  describe '[CentOS] percona class w/o parameters' do
    let(:node)  { 'percona' }
    let(:facts) { CENTOS_FACTS }

    it { is_expected.to contain_class('percona') }
    it { is_expected.to contain_class('percona::params') }
    it { is_expected.to contain_class('percona::preinstall') }
    it { is_expected.to contain_class('percona::install') }
    it { is_expected.to contain_class('percona::config') }
    it { is_expected.to contain_class('percona::config::client') }
    it { is_expected.to contain_class('percona::service') }
  end

  describe '[Debian] percona 8.0 with client and server' do
    let(:node)   { 'percona' }
    let(:facts)  { DEBIAN_FACTS }
    let(:params) { { client: true, server: true } }

    it { is_expected.to contain_class('percona::config::client') }
    it { is_expected.to contain_class('percona::config::server') }

    it { is_expected.to contain_package('percona-toolkit').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-client').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-server').with_ensure('installed') }
  end

  describe '[CentOS] percona 8.0 with client and server' do
    let(:node)   { 'percona' }
    let(:facts)  { CENTOS_FACTS }
    let(:params) { { client: true, server: true } }

    it { is_expected.to contain_class('percona::config::client') }
    it { is_expected.to contain_class('percona::config::server') }

    it { is_expected.to contain_package('percona-toolkit').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-client').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-server').with_ensure('installed') }
  end

  describe '[Debian] percona 5.7 (legacy) with client and server' do
    let(:node)   { 'percona' }
    let(:facts)  { DEBIAN_FACTS }
    let(:params) { { client: true, server: true, percona_version: '5.7' } }

    it { is_expected.to contain_package('percona-toolkit').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-client-5.7').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-server-5.7').with_ensure('installed') }
  end

  describe '[CentOS] percona 5.7 (legacy) with client and server' do
    let(:node)   { 'percona' }
    let(:facts)  { CENTOS_FACTS }
    let(:params) { { client: true, server: true, percona_version: '5.7' } }

    it { is_expected.to contain_package('percona-toolkit').with_ensure('installed') }
    it { is_expected.to contain_package('Percona-Server-client-57').with_ensure('installed') }
    it { is_expected.to contain_package('Percona-Server-server-57').with_ensure('installed') }
  end

  describe '[Debian] percona client only' do
    let(:node)   { 'percona' }
    let(:facts)  { DEBIAN_FACTS }
    let(:params) { { client: true, server: false } }

    it { is_expected.to contain_class('percona::config::client') }
    it { is_expected.not_to contain_package('percona-server-server') }
  end

  describe '[CentOS] percona client only' do
    let(:node)   { 'percona' }
    let(:facts)  { CENTOS_FACTS }
    let(:params) { { client: true, server: false } }

    it { is_expected.to contain_class('percona::config::client') }
    it { is_expected.not_to contain_package('percona-server-server') }
  end
end
