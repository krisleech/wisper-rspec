require 'spec_helper'



describe Wisper::RSpec::Matchers do
  context 'when included' do
    let(:class_includes_matchers) {
      Class.new do
        include Wisper::RSpec::Matchers
      end
    }

    it 'includes each matcher' do
      expect(class_includes_matchers.new).to be_kind_of(Wisper::RSpec::BroadcastMatcher)
      expect(class_includes_matchers.new).to be_kind_of(Wisper::RSpec::SubscriptionMatcher)
    end
  end
end
