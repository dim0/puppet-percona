require "#{File.join(File.dirname(__FILE__), '..', 'spec_helper.rb')}"

describe 'percona::install' do
  describe '[Debian] install class, client only (default)' do
    let(:node)  { 'percona' }
    let(:facts) { { os: { name: 'Debian', family: 'Debian', distro: { codename: 'bookworm' } }, kernel: 'Linux' } }

    it { is_expected.to contain_package('percona-server-client').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-common').with_ensure('installed') }
    it { is_expected.not_to contain_package('percona-server-server') }
  end

  describe '[CentOS] install class, client only (default)' do
    let(:node)  { 'percona' }
    let(:facts) { { os: { name: 'CentOS', family: 'RedHat' }, kernel: 'Linux' } }

    it { is_expected.to contain_package('percona-server-client').with_ensure('installed') }
    it { is_expected.to contain_package('percona-server-shared').with_ensure('installed') }
    it { is_expected.not_to contain_package('percona-server-server') }
  end
end
