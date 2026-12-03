# Static, opaque QR credentials for individual tickets.
#
# Each ticket stores a random `qr_nonce` (144 bits from SecureRandom) and the
# SHA-256 digest of its credential. The credential itself is never stored:
#
#   credential = "BME1-" + base64url(HMAC-SHA256(server_key, nonce))
#   digest     = SHA-256(credential)
#
# The server key is derived from secret_key_base, so a database dump alone
# (nonces + digests) is not enough to forge a valid QR. The credential is
# stable for the life of the ticket, carries no IDs or personal data, and is
# looked up only through its digest.
#
# Note: rotating SECRET_KEY_BASE changes every ticket's QR (and logs everyone
# out). Re-issue tickets after a key rotation.
module TicketQrCredential
  PREFIX = "BME1-".freeze
  FORMAT = /\ABME1-[A-Za-z0-9_-]{43}\z/
  KEY_SALT = "bookmyevent/ticket-qr-credential/v1".freeze

  module_function

  # Returns [nonce, digest] for a brand-new ticket.
  def generate
    nonce = SecureRandom.urlsafe_base64(18)
    [ nonce, digest(credential_for(nonce)) ]
  end

  def credential_for(nonce)
    raise ArgumentError, "nonce is required" if nonce.blank?

    mac = OpenSSL::HMAC.digest("SHA256", key, nonce)
    PREFIX + Base64.urlsafe_encode64(mac, padding: false)
  end

  def digest(credential)
    OpenSSL::Digest::SHA256.hexdigest(credential)
  end

  # Digest for a scanned value, or nil when it cannot be a BookMyEvent
  # credential (avoids a database query for junk input).
  def digest_for_scan(value)
    return unless value.is_a?(String)

    value = value.strip
    return unless FORMAT.match?(value)

    digest(value)
  end

  def key
    Rails.application.key_generator.generate_key(KEY_SALT, 32)
  end
end
