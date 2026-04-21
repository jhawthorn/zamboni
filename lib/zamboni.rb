# frozen_string_literal: true

require "set"

require_relative "zamboni/version"

class Object
  alias_method :deep_freeze, :freeze
end

class Array
  def deep_freeze
    return self if frozen?
    freeze
    each(&:deep_freeze)
    self
  end
end

class Hash
  def deep_freeze
    return self if frozen?
    freeze
    each do |k, v|
      k.deep_freeze
      v.deep_freeze
    end
    self
  end
end

class Set
  def deep_freeze
    return self if frozen?
    freeze
    each(&:deep_freeze)
    self
  end
end
