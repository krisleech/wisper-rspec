require 'wisper/testing'
require_relative 'matchers/broadcast_matcher'

module Wisper
  module RSpec
    module Matchers
      def self.included(base)
        base.include BroadcastMatcher
      end
    end
  end
end
