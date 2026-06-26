# Signaling channel for 1:1 teleconsultation video/audio calls.
#
# This carries only WebRTC signaling (SDP offers/answers + ICE candidates)
# between the booked patient and the assigned doctor; the media itself flows
# peer-to-peer and never touches the server. Joinability is re-checked here
# (in addition to the controller) so a stale or forged room_token cannot open
# a stream.
class TeleconsultationChannel < ApplicationCable::Channel
  def subscribed
    @appointment = Appointment.find_by(room_token: params[:room_token])

    if @appointment&.joinable_by?(current_user)
      stream_from stream_name
    else
      reject
    end
  end

  def unsubscribed
    # Let the remaining peer tear down cleanly if one side drops.
    relay('bye', {}) if @appointment&.room_token.present?
  end

  # Presence handshake: a peer announces it has joined so the other side knows
  # when to start (or restart) negotiation. Needed because the broadcast only
  # reaches peers already subscribed, so the initiator must wait for "ready".
  def ready(data)
    relay('ready', data)
  end

  def offer(data)
    relay('offer', data)
  end

  def answer(data)
    relay('answer', data)
  end

  def ice_candidate(data)
    relay('ice_candidate', data)
  end

  def bye(data)
    relay('bye', data)
  end

  private

  def stream_name
    "teleconsult_#{@appointment.room_token}"
  end

  # Re-broadcast a signaling payload to everyone on the room stream. Each
  # payload carries the sender's peer id ("from"), so a client ignores the
  # echo of its own messages.
  def relay(type, data)
    return unless @appointment&.room_token.present?

    ActionCable.server.broadcast(stream_name, (data || {}).merge('type' => type))
  end
end
