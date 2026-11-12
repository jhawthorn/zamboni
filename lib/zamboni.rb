# frozen_string_literal: true

require "set"

require_relative "zamboni/version"

module Zamboni
  SEEN_KEY = :__zamboni_seen
  private_constant :SEEN_KEY

  # Calls the block once per object over the course of a single top-level
  # #deep_freeze, so cycles terminate without relying on #frozen? (which
  # would skip the contents of collections that were frozen shallowly).
  def self.visit(obj)
    seen = Thread.current[SEEN_KEY]
    if seen
      unless seen.key?(obj)
        seen[obj] = true
        yield
      end
    else
      seen = {}.compare_by_identity
      seen[obj] = true
      Thread.current[SEEN_KEY] = seen
      begin
        yield
      ensure
        Thread.current[SEEN_KEY] = nil
      end
    end
    obj
  end
end

class Object
  def deep_freeze
    freeze
  end
end

class Array
  def deep_freeze
    Zamboni.visit(self) do
      freeze
      each(&:deep_freeze)
    end
  end
end

class Hash
  def deep_freeze
    Zamboni.visit(self) do
      freeze
      each do |k, v|
        k.deep_freeze
        v.deep_freeze
      end
      default.deep_freeze
    end
  end
end

class Set
  def deep_freeze
    Zamboni.visit(self) do
      freeze
      each(&:deep_freeze)
    end
  end
end
