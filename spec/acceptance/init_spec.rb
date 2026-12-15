# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'dnsmasq class' do
  context 'with default parameters' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          include dnsmasq
        PP
      end
    end

    describe package('dnsmasq') do
      it { is_expected.to be_installed }
    end

    describe file('/etc/dnsmasq.d') do
      it { is_expected.to be_directory }
      it { is_expected.to be_owned_by('root') }
      it { is_expected.to be_grouped_into('root') }
    end

    describe file('/etc/dnsmasq.conf') do
      it { is_expected.to be_file }
      it { is_expected.to be_owned_by('root') }
      it { is_expected.to be_grouped_into('root') }
      it { is_expected.to be_mode('644') }
      its(:content) { is_expected.to match(%r{^# File managed by puppet$}) }
      its(:content) { is_expected.to match(%r{^conf-dir=/etc/dnsmasq\.d$}) }
    end

    describe command('/usr/sbin/dnsmasq --test') do
      its(:exit_status) { is_expected.to eq(0) }
    end

    describe service('dnsmasq') do
      it { is_expected.to be_enabled }
      it { is_expected.to be_running }
    end
  end

  context 'with configs_hash' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          class { 'dnsmasq':
            configs_hash => {
              'acceptance' => {
                prio    => 20,
                content => "address=/acceptance.example/192.0.2.10\n",
              },
              'removed' => {
                ensure => 'absent',
                prio   => 21,
              },
            },
          }
        PP
      end
    end

    describe file('/etc/dnsmasq.d/20-acceptance') do
      it { is_expected.to be_file }
      it { is_expected.to be_owned_by('root') }
      it { is_expected.to be_grouped_into('root') }
      its(:content) { is_expected.to eq("address=/acceptance.example/192.0.2.10\n") }
    end

    describe file('/etc/dnsmasq.d/21-removed') do
      it { is_expected.not_to exist }
    end
  end

  context 'with dhcp_hosts_hash' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          class { 'dnsmasq':
            dhcp_hosts_hash => {
              'printer' => {
                mac      => '00:11:22:33:44:55',
                hostname => 'printer.example',
                ip       => '192.0.2.10',
                prio     => 50,
              },
            },
          }
        PP
      end
    end

    describe file('/etc/dnsmasq.d/50-dhcp-host_printer.example_00:11:22:33:44:55') do
      it { is_expected.to be_file }
      its(:content) { is_expected.to eq("dhcp-host=00:11:22:33:44:55,id:*,printer.example,192.0.2.10\n") }
    end
  end

  context 'with purge_config_dir' do
    before(:context) do
      on(default, 'mkdir -p /tmp/dnsmasq-acceptance.d && touch /tmp/dnsmasq-acceptance.d/unmanaged.conf')
    end

    after(:context) do
      on(default, 'rm -rf /tmp/dnsmasq-acceptance.d /tmp/dnsmasq-acceptance.conf')
    end

    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          class { 'dnsmasq':
            config_dir       => '/tmp/dnsmasq-acceptance.d',
            config_file      => '/tmp/dnsmasq-acceptance.conf',
            purge_config_dir => true,
          }
        PP
      end
    end

    describe file('/tmp/dnsmasq-acceptance.d') do
      it { is_expected.to be_directory }
    end

    describe file('/tmp/dnsmasq-acceptance.d/unmanaged.conf') do
      it { is_expected.not_to exist }
    end

    describe file('/tmp/dnsmasq-acceptance.conf') do
      it { is_expected.to be_file }
      its(:content) { is_expected.to match(%r{^conf-dir=/tmp/dnsmasq-acceptance\.d$}) }
    end
  end
end
