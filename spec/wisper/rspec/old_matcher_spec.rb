require_relative '../../../lib/wisper/rspec/matchers'

describe 'including mis-capitalized matcher' do
  let(:class_includes_matcher) {
    Class.new do
      include Wisper::Rspec::BroadcastMatcher
    end
  }
  it 'raises an exception' do
    expect {
      class_includes_matcher
    }.to raise_error(/include Wisper::RSpec::BroadcastMatcher instead of/)
  end
end
