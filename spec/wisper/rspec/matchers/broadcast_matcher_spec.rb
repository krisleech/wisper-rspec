require 'wisper'
require_relative '../../../../lib/wisper/rspec/matchers/broadcast_matcher'

describe Wisper::RSpec::BroadcastMatcher do
  subject {
    Class.new { include Wisper::RSpec::BroadcastMatcher }.new
  }

  describe '#broadcast' do
    let(:publisher_class) { Class.new { include Wisper::Publisher } }
    let(:publisher)       { publisher_class.new }

    it 'passes when publisher broadcasts inside block' do
      expect { publisher.send(:broadcast, :foobar) }.to subject.broadcast(:foobar)
    end

    context "with arguments" do
      it 'passes when publisher broadcasts inside block' do
        expect { publisher.send(:broadcast, :fizzbuzz, 12345) }
          .to subject.broadcast(:fizzbuzz, 12345)
      end

      it 'passes without arguments when publisher broadcasts inside block' do
        expect { publisher.send(:broadcast, :fizzbuzz, 12345) }
          .to subject.broadcast(:fizzbuzz)
      end

      it 'fails with incorrect arguments when publisher broadcasts inside block' do
        expect { publisher.send(:broadcast, :fizzbuzz, 12345) }
          .not_to subject.broadcast(:fizzbuzz, 98765)
      end
    end

    it 'passes with not_to when publisher does not broadcast inside block' do
      expect { publisher }.not_to subject.broadcast(:foobar)
    end
  end
end

describe Wisper::RSpec::BroadcastMatcher::Matcher do
  let(:event_name) { 'it_happened' }
  let(:matcher)    { described_class.new(event_name) }

  let(:broadcaster) do
    Class.new do
      include Wisper.publisher

      public :broadcast
    end.new
  end

  context 'matching event broadcast' do
    let(:block) do
      Proc.new do
        broadcaster.broadcast(event_name)
      end
    end

    describe '#matches?' do
      it 'returns true' do
        expect(matcher.matches?(block)).to be_truthy
      end
    end
  end

  context 'no events broadcast' do
    let(:block) { Proc.new {} }

    describe '#matches?' do
      it 'returns false' do
        expect(matcher.matches?(block)).to be_falsey
      end
    end

    describe '#failure_message' do
      before { matcher.matches?(block) }

      it 'has descriptive failure message' do
        expect(matcher.failure_message).to eq "expected publisher to broadcast #{event_name} event (no events broadcast)"
      end
    end
  end

  context 'non-matching event broadcast' do
    let(:block) do
      Proc.new do
        broadcaster.broadcast('event1')
        broadcaster.broadcast('event2')
      end
    end

    describe '#matches?' do
      it 'returns false' do
        expect(matcher.matches?(block)).to be_falsey
      end
    end

    describe '#failure_message' do
      before { matcher.matches?(block) }

      it 'has descriptive failure message' do
        expect(matcher.failure_message).to eq "expected publisher to broadcast it_happened event (not included in event1, event2)"
      end
    end
  end
end
