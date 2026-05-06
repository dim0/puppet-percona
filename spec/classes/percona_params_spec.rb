require "#{File.join(File.dirname(__FILE__), '..', 'spec_helper.rb')}"

describe 'percona::params' do
  describe '[Debian] default parameters' do
    let(:node)  { 'percona' }
    let(:facts) { { os: { name: 'Debian', family: 'Debian', distro: { codename: 'bookworm' } }, kernel: 'Linux' } }

    it { is_expected.to contain_class('percona::params') }
  end

  describe '[CentOS] default parameters' do
    let(:node)  { 'percona' }
    let(:facts) { { os: { name: 'CentOS', family: 'RedHat' }, kernel: 'Linux' } }

    it { is_expected.to contain_class('percona::params') }
  end
end
