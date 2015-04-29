require 'wisper/testing'
require_relative 'matchers/broadcast_matcher'
require_relative 'matchers/subscription_matcher'

module Wisper
  module RSpec
    module Matchers
      def self.included(base)
        base.include BroadcastMatcher
        base.include SubscriptionMatcher
      end
    end
  end
end
