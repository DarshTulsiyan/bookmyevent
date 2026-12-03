class WaitlistEntriesController < ApplicationController
  before_action :attendee_only

  def create
    tier  = TicketTier.includes(:event).find_by(id: params[:ticket_tier_id])
    return head :not_found unless tier
    return head :not_found unless tier.event.approved? && tier.event.starts_at.future?

    entry = WaitlistEntry.find_or_initialize_by(
      user:        current_user,
      ticket_tier: tier,
      status:      :waiting
    )

    if entry.new_record?
      entry.event = tier.event
      entry.save!
      redirect_to event_path(tier.event),
                  notice: "You're on the waitlist for #{tier.name}. We'll notify you if a spot opens.",
                  status: :see_other
    else
      redirect_to event_path(tier.event),
                  notice: "You're already on the waitlist for #{tier.name}.",
                  status: :see_other
    end
  rescue ActiveRecord::RecordInvalid => e
    redirect_to event_path(tier.event),
                alert: e.record.errors.full_messages.to_sentence,
                status: :see_other
  end

  def destroy
    entry = current_user.waitlist_entries.find_by(id: params[:id])
    return head :not_found unless entry

    entry.update!(status: :abandoned)

    redirect_to event_path(entry.event),
                notice: "You've left the waitlist for #{entry.ticket_tier.name}.",
                status: :see_other
  end
end
