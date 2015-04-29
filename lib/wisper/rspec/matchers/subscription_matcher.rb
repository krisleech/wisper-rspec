require 'wisper/testing'
require 'rspec/matchers'
require 'rspec/expectations'

module Wisper
  module RSpec
    module SubscriptionMatcher
      class Matcher
        def initialize(event, listener, publisher = nil)
          @event = event
          @listener = listener
          @publisher = publisher
        end

        attr_reader :event
        attr_reader :listener
        attr_reader :publisher

        def match?
          is_subscribed? && responds_to_event?
        end

        def failure_message
          if publisher
            expect_msg = "expected #{listener} to be subscribed to events on publisher #{publisher}"
          else
            expect_msg = "expected #{listener} to be subscribed to events from Wisper"
          end

          reasons = []
          reasons << "it has not subscribed" unless is_subscribed?
          reasons << "it does not respond to `#{event}` method" unless responds_to_event?

          "#{expect_msg}, but #{reasons.join(' and ')}"
        end

        def failure_message_when_negated
          if publisher
            "expected #{listener} not to be subscribed to events on publisher #{publisher}"
          else
            "expected #{listener} not to be subscribed to events from Wisper"
          end
        end

        def is_subscribed?
          if publisher
            publisher.wisper_subscribed_locally?(listener) ||
              Wisper.subscribed_to_publisher?(listener, publisher)
          else
            Wisper.subscribed?(listener)
          end
        end

        def responds_to_event?
          listener.respond_to? event
        end
      end

      def self.included(base)
        ::RSpec::Matchers.define :be_subscribed_to do |event|
          match do |listener|
            Matcher.new(event, listener, publisher).match?
          end

          attr_reader(:publisher)
          private(:publisher)
          chain :on do |publisher|
            instance_variable_set(:"@publisher", publisher)
          end

          failure_message do |listener|
            Matcher.new(event, listener, publisher).failure_message
          end

          failure_message_when_negated do |listener|
            Matcher.new(event, listener, publisher).failure_message_when_negated
          end
        end
      end
    end
  end
end
