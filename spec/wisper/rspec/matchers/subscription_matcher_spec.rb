require 'spec_helper'

describe Wisper::RSpec::SubscriptionMatcher do
  let(:publisher_class) {
    Class.new do
      include Wisper::Publisher
      def initialize(name)
        @name = name
      end
      def to_s
        "Publisher<#{@name}>"
      end
    end
  }
  let(:publisher) { publisher_class.new('M') }
  let(:subscribed_publisher) { publisher_class.new('S') }
  let(:listener_class) {
    Class.new do
      def to_s
        'Listener'
      end
    end
  }
  let(:listener_class_with_event) {
    Class.new do
      def event_name
        true
      end
      def to_s
        'Listener'
      end
    end
  }
  let(:listener) { listener_class.new }

  describe '#be_subscribed_to' do
    context 'when not subscribed' do
      context 'matching globally' do
        it 'does not match' do
          expect(listener).to_not be_subscribed_to(:event_name)
        end
      end
      context 'matching a specific publisher' do
        it 'does not match' do
          expect(listener).to_not be_subscribed_to(:event_name).on(publisher)
        end
      end
    end

    context 'when subscribed globally' do
      before do
        Wisper.subscribe(listener)
      end

      context 'but the method does not exist' do
        it 'does not match' do
          expect(listener).to_not be_subscribed_to(:event_name)
        end
      end

      context 'and the method exists' do
        let(:listener_class) { listener_class_with_event }

        it 'matches' do
          expect(listener).to be_subscribed_to(:event_name)
        end
      end
    end

    context 'when subscribed to a specific publisher' do
      before do
        publisher.subscribe(listener)
      end

      context 'but the method does not exist' do
        it 'does not match' do
          expect(listener).to_not be_subscribed_to(:event_name).on(publisher)
        end
      end

      context 'and the method exists' do
        let(:listener_class) { listener_class_with_event }

        it 'matches' do
          expect(listener).to be_subscribed_to(:event_name).on(publisher)
        end
      end
    end
  end
  
  describe Wisper::RSpec::SubscriptionMatcher::Matcher do
    let(:event) { 'event_name' }
    subject { described_class.new(event, listener, publisher) }

    context 'when not subscribed' do
      context 'matching globally' do
        let(:publisher) { nil }

        it { is_expected.to_not be_match }
        it 'has the correct failure message' do
          expect(subject.failure_message)
            .to eq(
              'expected Listener to be subscribed to events from Wisper, ' \
              'but it has not subscribed and it does not respond to `event_name` method',
            )
        end
      end

      context 'matching a specific publisher' do
        it { is_expected.to_not be_match }
        it 'has the correct failure message' do
          expect(subject.failure_message)
          .to eq(
            'expected Listener to be subscribed to events on publisher Publisher<M>, ' \
            'but it has not subscribed and it does not respond to `event_name` method',
          )
        end
      end
    end

    context 'when subscribed on a specific object' do
      before do
        subscribed_publisher.subscribe(listener) if subscribed_publisher
      end

      context 'but the method does not exist' do
        context 'matching globally' do
          let(:publisher) { nil }

          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events from Wisper, ' \
                'but it has not subscribed' \
                ' and it does not respond to `event_name` method',
              )
          end
        end

        context 'matching a different publisher' do
          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events on publisher Publisher<M>, ' \
                'but it has not subscribed' \
                ' and it does not respond to `event_name` method',
              )
          end
        end

        context 'matching the specific publisher' do
          let(:subscribed_publisher) { publisher }

          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events on publisher Publisher<M>, ' \
                'but it does not respond to `event_name` method',
              )
          end
        end
      end

      context 'and the method exists' do
        let(:listener_class) { listener_class_with_event }

        context 'matching globally' do
          let(:publisher) { nil }

          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events from Wisper, ' \
                'but it has not subscribed',
              )
          end
        end

        context 'matching a different publisher' do
          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events on publisher Publisher<M>, ' \
                'but it has not subscribed',
              )
          end
        end

        context 'matching the specific publisher' do
          let(:subscribed_publisher) { publisher }

          it { is_expected.to be_match }
          it 'has the correct failure message when negated' do
            expect(subject.failure_message_when_negated)
              .to eq 'expected Listener not to be subscribed to events on publisher Publisher<M>'
          end
        end
      end
    end

    context 'when subscribed globally' do
      before do
        Wisper.subscribe(listener)
      end

      context 'but the method does not exist' do
        context 'matching globally' do
          let(:publisher) { nil }

          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events from Wisper, ' \
                'but it does not respond to `event_name` method',
              )
          end
        end

        context 'matching a specific publisher' do
          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events on publisher Publisher<M>, ' \
                'but it has not subscribed ' \
                'and it does not respond to `event_name` method',
              )
          end
        end
      end

      context 'and the method exists' do
        let(:listener_class) { listener_class_with_event }

        context 'matching globally' do
          let(:publisher) { nil }

          it { is_expected.to be_match }
          it 'has the correct failure message when negated' do
            expect(subject.failure_message_when_negated)
              .to eq(
                'expected Listener not to be subscribed to events from Wisper',
              )
          end
        end

        context 'matching a specific publisher' do
          it { is_expected.to_not be_match }
          it 'has the correct failure message' do
            expect(subject.failure_message)
              .to eq(
                'expected Listener to be subscribed to events on publisher Publisher<M>, ' \
                'but it has not subscribed',
              )
          end
        end
      end
    end
  end
end
