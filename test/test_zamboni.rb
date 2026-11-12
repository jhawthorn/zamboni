# frozen_string_literal: true

require "test_helper"
require "set"

class TestZamboni < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::Zamboni::VERSION
  end

  def test_object_deep_freeze_is_alias_of_freeze
    obj = Object.new
    assert_same obj, obj.deep_freeze
    assert_predicate obj, :frozen?
  end

  def test_object_deep_freeze_on_already_frozen_immediates
    assert_predicate 1.deep_freeze, :frozen?
    assert_predicate :sym.deep_freeze, :frozen?
    assert_predicate nil.deep_freeze, :frozen?
  end

  def test_object_deep_freeze_on_string
    s = +"hello"
    refute_predicate s, :frozen?
    s.deep_freeze
    assert_predicate s, :frozen?
  end

  def test_array_deep_freeze_freezes_self
    a = [1, 2, 3]
    assert_same a, a.deep_freeze
    assert_predicate a, :frozen?
  end

  def test_array_deep_freeze_freezes_elements
    s = +"inner"
    a = [s]
    a.deep_freeze
    assert_predicate a, :frozen?
    assert_predicate s, :frozen?
  end

  def test_array_deep_freeze_recurses
    inner = [+"a", +"b"]
    outer = [inner]
    outer.deep_freeze
    assert_predicate outer, :frozen?
    assert_predicate inner, :frozen?
    assert(inner.all?(&:frozen?))
  end

  def test_array_deep_freeze_handles_cycles
    a = []
    a << a
    a.deep_freeze
    assert_predicate a, :frozen?
  end

  def test_hash_deep_freeze_freezes_self
    h = { a: 1 }
    assert_same h, h.deep_freeze
    assert_predicate h, :frozen?
  end

  def test_hash_deep_freeze_freezes_keys_and_values
    # Strings get dup'd+frozen by Hash on insertion, so use an Array key
    # to verify we freeze the caller's object, not an internal copy.
    k = [+"k"]
    v = +"value"
    h = { k => v }
    h.deep_freeze
    assert_predicate h, :frozen?
    assert_predicate k, :frozen?
    assert_predicate k.first, :frozen?
    assert_predicate v, :frozen?
  end

  def test_hash_deep_freeze_recurses_into_nested_collections
    inner_array = [+"x"]
    inner_hash = { k: +"v" }
    h = { arr: inner_array, sub: inner_hash }
    h.deep_freeze
    assert_predicate inner_array, :frozen?
    assert_predicate inner_array.first, :frozen?
    assert_predicate inner_hash, :frozen?
    assert_predicate inner_hash[:k], :frozen?
  end

  def test_hash_deep_freeze_handles_cycles
    h = {}
    h[:self] = h
    h.deep_freeze
    assert_predicate h, :frozen?
  end

  def test_set_deep_freeze_freezes_self
    s = Set[1, 2, 3]
    assert_same s, s.deep_freeze
    assert_predicate s, :frozen?
  end

  def test_set_deep_freeze_freezes_elements
    # Set is backed by a Hash, so string members would be dup'd+frozen.
    # Use an Array member to verify we freeze the caller's object.
    inner = [+"member"]
    s = Set[inner]
    s.deep_freeze
    assert_predicate s, :frozen?
    assert_predicate inner, :frozen?
    assert_predicate inner.first, :frozen?
  end

  def test_set_deep_freeze_recurses
    inner_array = [+"x"]
    s = Set[inner_array]
    s.deep_freeze
    assert_predicate inner_array, :frozen?
    assert_predicate inner_array.first, :frozen?
  end

  def test_array_deep_freeze_freezes_elements_of_frozen_array
    s = +"inner"
    a = [s].freeze
    a.deep_freeze
    assert_predicate s, :frozen?
  end

  def test_array_deep_freeze_recurses_into_frozen_nested_array
    s = +"inner"
    outer = [[s].freeze]
    outer.deep_freeze
    assert_predicate s, :frozen?
  end

  def test_hash_deep_freeze_freezes_values_of_frozen_hash
    v = +"value"
    h = { k: v }.freeze
    h.deep_freeze
    assert_predicate v, :frozen?
  end

  def test_set_deep_freeze_freezes_elements_of_frozen_set
    inner = [+"member"]
    s = Set[inner].freeze
    s.deep_freeze
    assert_predicate inner, :frozen?
  end

  def test_deep_freeze_handles_cycles_through_frozen_collections
    s = +"x"
    a = [s]
    h = { a: a }
    a << h
    a.freeze
    h.freeze
    a.deep_freeze
    assert_predicate s, :frozen?
  end

  def test_deep_freeze_shared_element
    shared = [+"x"]
    a = [shared, shared]
    a.deep_freeze
    assert_predicate shared, :frozen?
    assert_predicate shared.first, :frozen?
  end

  def test_deep_freeze_can_be_called_again_after_exception
    bad = Object.new
    def bad.deep_freeze = raise("nope")
    assert_raises(RuntimeError) { [bad].deep_freeze }

    s = +"x"
    [s].deep_freeze
    assert_predicate s, :frozen?
  end

  def test_object_deep_freeze_calls_overridden_freeze
    klass = Class.new do
      attr_reader :called

      def freeze
        @called = true
        super
      end
    end
    obj = klass.new
    assert_same obj, obj.deep_freeze
    assert obj.called
    assert_predicate obj, :frozen?
  end

  def test_hash_deep_freeze_freezes_default_value
    default = []
    h = Hash.new(default)
    h.deep_freeze
    assert_predicate default, :frozen?
  end
end
