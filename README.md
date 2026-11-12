# Zamboni

Zamboni adds `#deep_freeze`, which freezes an object along with everything
inside it.

```ruby
require "zamboni"

config = { hosts: ["a.example", "b.example"], opts: { retries: 3 } }.deep_freeze
config.frozen?                 # => true
config[:hosts].frozen?         # => true
config[:hosts].first.frozen?   # => true
config[:opts].frozen?          # => true
```

`Array`, `Hash` and `Set` freeze themselves and then call `#deep_freeze`
on their contents (for `Hash`, that's keys, values and the default value).
Every other object just calls `#freeze`, so instance variables of arbitrary
objects aren't touched. To make your own classes freeze deeply, define
`#deep_freeze` on them.

Cycles and shared references are fine, and collections which were already
frozen still have their contents frozen.

`#deep_freeze` returns the receiver.

## Installation

```bash
bundle add zamboni
```

## Development

Run `bin/setup` to install dependencies and `bundle exec rake test` to run
the tests.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the Zamboni project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/jhawthorn/zamboni/blob/main/CODE_OF_CONDUCT.md).
