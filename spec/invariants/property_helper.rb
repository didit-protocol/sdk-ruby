# frozen_string_literal: true

require "json"
require "openssl"

module InvariantHelpers
  UNICODE_POOL = [
    "a", "z", "0", "9", " ", "-", "_", "/", "\\", "\"", "'", "\n", "\t", "\r", "\b", "\f",
    "\u0000", "\u0007", "\u001f", "\u007f", "é", "ñ", "ü", "ß", "Ω", "ж", "中", "日", "한국어",
    "العربية", "🚀", "🔒", "\u2028", "\u2029"
  ].freeze

  PRINTABLE_ASCII = (0x21..0x7e).map(&:chr).freeze

  module_function

  def random_string(rng, max_len: 24)
    Array.new(rng.rand(0..max_len)) { UNICODE_POOL[rng.rand(UNICODE_POOL.size)] }.join
  end

  def random_ascii_key(rng, len: 24)
    Array.new(len) { PRINTABLE_ASCII[rng.rand(PRINTABLE_ASCII.size)] }.join
  end

  def random_json_scalar(rng)
    case rng.rand(8)
    when 0 then nil
    when 1 then true
    when 2 then false
    when 3 then rng.rand((-10**18)..(10**18))
    when 4 then rng.rand(-1000..1000).to_f
    when 5 then (rng.rand(-10_000..10_000) / 100.0)
    when 6 then [1e-5, 1e-7, 1.5e-5, 1e16, 1e20, -0.0, 0.0, 87.0, 3.141592653589793][rng.rand(9)]
    else random_string(rng, max_len: 16)
    end
  end

  def random_json_value(rng, depth: 0, max_depth: 3)
    return random_json_scalar(rng) if depth >= max_depth

    case rng.rand(5)
    when 0 then random_json_hash(rng, depth: depth + 1, max_depth: max_depth, max_keys: 4)
    when 1 then Array.new(rng.rand(0..4)) { random_json_value(rng, depth: depth + 1, max_depth: max_depth) }
    else random_json_scalar(rng)
    end
  end

  def random_json_hash(rng, depth: 0, max_depth: 3, max_keys: 6)
    out = {}
    rng.rand(0..max_keys).times do
      out[random_string(rng, max_len: 12)] = random_json_value(rng, depth: depth + 1, max_depth: max_depth)
    end
    out
  end

  def flip_bit(bytes, byte_index, bit_index)
    copy = bytes.b.dup
    copy.setbyte(byte_index, copy.getbyte(byte_index) ^ (1 << bit_index))
    copy
  end

  def sign_hmac(secret, data)
    OpenSSL::HMAC.hexdigest("SHA256", secret, data)
  end

  def shuffle_hash_deep(value, rng)
    case value
    when Hash
      value.keys.shuffle(random: rng).to_h { |k| [k, shuffle_hash_deep(value[k], rng)] }
    when Array
      value.map { |item| shuffle_hash_deep(item, rng) }
    else
      value
    end
  end
end
