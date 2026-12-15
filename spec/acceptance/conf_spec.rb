# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'dnsmasq::conf define' do
  after(:context) do
    on(default, 'rm -f /etc/dnsmasq.d/30-acceptance /etc/dnsmasq.d/10-acceptance-absent /etc/dnsmasq.d/10-acceptance-invalid')
  end

  context 'with content and prio' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          include dnsmasq

          dnsmasq::conf { 'acceptance':
            prio    => 30,
            content => "server=/acceptance.example/192.0.2.53\n",
          }
        PP
      end
    end

    describe file('/etc/dnsmasq.d/30-acceptance') do
      it { is_expected.to be_file }
      it { is_expected.to be_owned_by('root') }
      it { is_expected.to be_grouped_into('root') }
      its(:content) { is_expected.to eq("server=/acceptance.example/192.0.2.53\n") }
    end
  end

  context 'with ensure absent' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PP
          include dnsmasq

          dnsmasq::conf { 'acceptance-absent':
            ensure => 'absent',
          }
        PP
      end
    end

    describe file('/etc/dnsmasq.d/10-acceptance-absent') do
      it { is_expected.not_to exist }
    end
  end

  context 'with invalid content' do
    it 'fails validation' do
      manifest = <<~PP
        include dnsmasq

        dnsmasq::conf { 'acceptance-invalid':
          content => "invalid-option=foo\n",
        }
      PP

      result = apply_manifest(manifest, expect_failures: true)
      expect(result.output).to match(%r{--test --conf-file=})
    end
  end
end
