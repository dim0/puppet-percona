require "#{File.join(File.dirname(__FILE__), '..', 'spec_helper.rb')}"

describe 'percona::preinstall' do
  describe '[Debian] preinstall sets up apt source and key' do
    let(:node)  { 'percona' }
    let(:facts) { { os: { name: 'Debian', family: 'Debian', distro: { codename: 'bookworm' } }, kernel: 'Linux' } }

    it { is_expected.to contain_class('percona::preinstall') }

    it {
      is_expected.to contain_apt__key('percona').with(
        id: '4D1BB29D63D98E422B2113B19334A25F8507EFA5',
      )
    }

    it {
      is_expected.to contain_apt__source('percona').with(
        location: 'https://repo.percona.com/apt',
        release:  'bookworm',
        repos:    'main',
      )
    }
  end

  describe '[CentOS] preinstall installs percona-release RPM' do
    let(:node)  { 'percona' }
    let(:facts) { { os: { name: 'CentOS', family: 'RedHat' }, kernel: 'Linux' } }

    it { is_expected.to contain_class('percona::preinstall') }
    it { is_expected.to contain_package('percona-release').with_ensure('installed') }
  end
end
