require 'rails_helper'

RSpec.describe TeleconsultationChannel, type: :channel do
  let(:doctor)  { create(:verified_doctor) }
  let(:patient) { create(:patient) }
  let(:start)   { 2.minutes.from_now }

  def teleconsult(**attrs)
    defaults = {
      doctor: doctor, patient: patient,
      appointment_type: :teleconsultation,
      status: :confirmed, payment_status: :partial_paid,
      scheduled_start: start, scheduled_end: start + 30.minutes
    }
    create(:appointment, **defaults.merge(attrs))
  end

  let(:appointment) { teleconsult }

  it "subscribes the booked patient and streams from the room" do
    stub_connection(current_user: patient)
    subscribe(room_token: appointment.room_token)

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("teleconsult_#{appointment.room_token}")
  end

  it "subscribes the assigned doctor" do
    stub_connection(current_user: doctor)
    subscribe(room_token: appointment.room_token)

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("teleconsult_#{appointment.room_token}")
  end

  it "rejects a non-participant" do
    stub_connection(current_user: create(:patient))
    subscribe(room_token: appointment.room_token)

    expect(subscription).to be_rejected
  end

  it "rejects an unknown room token" do
    stub_connection(current_user: patient)
    subscribe(room_token: "does-not-exist")

    expect(subscription).to be_rejected
  end

  it "rejects a connection outside the join window" do
    future = teleconsult(scheduled_start: 3.hours.from_now,
                         scheduled_end: 3.hours.from_now + 30.minutes)
    stub_connection(current_user: patient)
    subscribe(room_token: future.room_token)

    expect(subscription).to be_rejected
  end

  it "relays a signaling offer to the room stream" do
    stub_connection(current_user: doctor)
    subscribe(room_token: appointment.room_token)

    expect {
      perform(:offer, "sdp" => "v=0", "from" => "peer-1")
    }.to have_broadcasted_to("teleconsult_#{appointment.room_token}")
      .with(hash_including("type" => "offer", "sdp" => "v=0", "from" => "peer-1"))
  end
end
