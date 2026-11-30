require "rails_helper"

RSpec.describe "Ticket QR credentials", type: :model do
  let(:ticket) { FactoryBot.create(:ticket) }

  it "assigns every new ticket a nonce and digest" do
    expect(ticket.qr_nonce).to be_present
    expect(ticket.qr_token_digest).to match(/\A\h{64}\z/)
  end

  it "uses at least 128 bits of randomness for the nonce" do
    # 18 random bytes, base64url encoded without padding = 24 chars.
    expect(Base64.urlsafe_decode64(ticket.qr_nonce).bytesize).to be >= 16
  end

  it "produces an opaque credential in a fixed format" do
    expect(ticket.qr_credential).to match(TicketQrCredential::FORMAT)
  end

  it "keeps the credential stable across reloads" do
    first = ticket.qr_credential

    expect(Ticket.find(ticket.id).qr_credential).to eq(first)
  end

  it "stores only a digest, never the raw credential" do
    raw = ticket.qr_credential
    stored = Ticket.where(id: ticket.id).pick(*Ticket.column_names).map(&:to_s)

    expect(stored).not_to include(raw)
    expect(ticket.qr_token_digest).to eq(OpenSSL::Digest::SHA256.hexdigest(raw))
  end

  it "does not embed the ticket, booking, event or user identifiers or PII" do
    payload = ticket.qr_credential.delete_prefix(TicketQrCredential::PREFIX)
    user = ticket.user

    expect(ticket.qr_credential).not_to include(user.email)
    expect(ticket.qr_credential).not_to include(user.name)
    expect(payload).not_to eq(ticket.id.to_s)
    expect(ticket.qr_credential).not_to match(/ticket|user|event|booking/i)
  end

  it "gives each ticket in a booking a different credential" do
    others = Array.new(3) do
      FactoryBot.create(:ticket, booking: ticket.booking, ticket_tier: ticket.ticket_tier)
    end
    credentials = ([ ticket ] + others).map(&:qr_credential)

    expect(credentials.uniq.size).to eq(4)
  end

  it "resolves a scanned credential to exactly its ticket" do
    other = FactoryBot.create(:ticket, booking: ticket.booking, ticket_tier: ticket.ticket_tier)

    expect(Ticket.find_by_qr_credential(ticket.qr_credential)).to eq(ticket)
    expect(Ticket.find_by_qr_credential(other.qr_credential)).to eq(other)
  end

  it "tolerates surrounding whitespace from scanners" do
    expect(Ticket.find_by_qr_credential("  #{ticket.qr_credential}\n")).to eq(ticket)
  end

  it "rejects malformed, guessed or non-string values without a match" do
    ticket

    expect(Ticket.find_by_qr_credential(nil)).to be_nil
    expect(Ticket.find_by_qr_credential("")).to be_nil
    expect(Ticket.find_by_qr_credential(ticket.id.to_s)).to be_nil
    expect(Ticket.find_by_qr_credential("/checkin/#{ticket.id}")).to be_nil
    expect(Ticket.find_by_qr_credential(ticket.qr_token_digest)).to be_nil
    expect(Ticket.find_by_qr_credential(ticket.qr_nonce)).to be_nil
    expect(Ticket.find_by_qr_credential("BME1-#{'A' * 43}")).to be_nil
    expect(Ticket.find_by_qr_credential([ ticket.qr_credential ])).to be_nil
    expect(Ticket.find_by_qr_credential({ "a" => ticket.qr_credential })).to be_nil
  end

  it "does not let a database leak forge credentials without the server key" do
    # The nonce alone is not the credential; it must be HMACed with a key
    # derived from secret_key_base.
    expect(ticket.qr_credential).not_to include(ticket.qr_nonce)
    expect(TicketQrCredential.digest("BME1-#{ticket.qr_nonce}")).not_to eq(ticket.qr_token_digest)
  end

  it "enforces unique digests in the database" do
    other = FactoryBot.create(:ticket)

    expect {
      other.update_columns(qr_token_digest: ticket.qr_token_digest)
    }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "does not allow a checked-in-by organizer without a check-in time" do
    organizer = FactoryBot.create(:user, :organizer)

    expect {
      ticket.update_columns(checked_in_by_id: organizer.id, checked_in_at: nil)
    }.to raise_error(ActiveRecord::StatementInvalid, /tickets_checked_in_by_requires_checked_in_at/)
  end

  describe ".id_from_ticket_code" do
    it "accepts the human-facing Ticket ID formats" do
      expect(Ticket.id_from_ticket_code("#00042")).to eq(42)
      expect(Ticket.id_from_ticket_code("00042")).to eq(42)
      expect(Ticket.id_from_ticket_code(" 42 ")).to eq(42)
      expect(Ticket.id_from_ticket_code("T42")).to eq(42)
      expect(Ticket.id_from_ticket_code("tkt-42")).to eq(42)
    end

    it "rejects anything else" do
      expect(Ticket.id_from_ticket_code("alice")).to be_nil
      expect(Ticket.id_from_ticket_code("#0")).to be_nil
      expect(Ticket.id_from_ticket_code("42; DROP TABLE tickets")).to be_nil
      expect(Ticket.id_from_ticket_code("1" * 19)).to be_nil
      expect(Ticket.id_from_ticket_code(nil)).to be_nil
    end
  end

  it "filters QR credentials from logs" do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)

    expect(filter.filter("qr_token" => ticket.qr_credential)).to eq("qr_token" => "[FILTERED]")
  end
end
