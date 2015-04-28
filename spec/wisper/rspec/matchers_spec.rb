require_relative '../../../lib/wisper/rspec/matchers'

describe Wisper::RSpec::Matchers do
  context 'when included' do
    let(:class_includes_matchers) {
      Class.new do
        include Wisper::RSpec::Matchers
      end
    }

    it 'includes the BroadcastMatcher' do
      expect(class_includes_matchers.new).to be_kind_of(Wisper::RSpec::BroadcastMatcher)
    end
  end
end
