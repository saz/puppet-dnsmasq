# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'dnsmasq::dhcp_host define' do
  after(:context) do
    on(default, 'rm -f /etc/dnsmasq.d/60-dhcp-host_client.example_00:11:22:33:44:66')
  end

  context 'with hostname and ip' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          include dnsmasq

          dnsmasq::dhcp_host { 'acceptance-client':
            mac      => '00:11:22:33:44:66',
            hostname => 'client.example',
            ip       => '192.0.2.20',
            prio     => 60,
          }
        PP
      end
    end

    describe file('/etc/dnsmasq.d/60-dhcp-host_client.example_00:11:22:33:44:66') do
      it { is_expected.to be_file }
      it { is_expected.to be_owned_by('root') }
      it { is_expected.to be_grouped_into('root') }
      its(:content) { is_expected.to eq("dhcp-host=00:11:22:33:44:66,id:*,client.example,192.0.2.20\n") }
    end
  end
end
