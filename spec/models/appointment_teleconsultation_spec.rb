require 'rails_helper'

# Teleconsultation behaviour on Appointment. Kept in its own file so the
# teleconsultation feature is self-contained; attributes are set inline rather
# than via factory traits to avoid coupling to the shared factory.
RSpec.describe Appointment, type: :model do
  let(:doctor)  { create(:verified_doctor) }
  let(:patient) { create(:patient) }

  def teleconsult(**attrs)
    start = 2.minutes.from_now
    defaults = {
      doctor: doctor, patient: patient,
      appointment_type: :teleconsultation,
      status: :confirmed, payment_status: :partial_paid,
      scheduled_start: start, scheduled_end: start + 30.minutes
    }
    create(:appointment, **defaults.merge(attrs))
  end

  describe "appointment_type" do
    it "defaults to in_person" do
      expect(build(:appointment)).to be_in_person
    end

    it "can be a teleconsultation" do
      expect(teleconsult).to be_teleconsultation
    end
  end

  describe "room_token" do
    it "is generated when created as a teleconsultation" do
      expect(teleconsult.room_token).to be_present
    end

    it "is not generated for in-person appointments" do
      appt = create(:appointment, doctor: doctor, patient: patient)
      expect(appt.room_token).to be_nil
    end

    it "is ensured on confirm_payment! if missing" do
      appt = create(:appointment, doctor: doctor, patient: patient,
                                  appointment_type: :teleconsultation)
      appt.update_column(:room_token, nil)
      appt.reload.confirm_payment!
      expect(appt.reload.room_token).to be_present
    end

    it "is cleared when the appointment is cancelled" do
      appt = teleconsult
      expect(appt.room_token).to be_present
      appt.update!(status: :cancelled)
      expect(appt.room_token).to be_nil
    end
  end

  describe "#joinable_by?" do
    it "is true for the patient when paid, confirmed and inside the window" do
      expect(teleconsult.joinable_by?(patient)).to be(true)
    end

    it "is true for the assigned doctor" do
      expect(teleconsult.joinable_by?(doctor)).to be(true)
    end

    it "is false for a non-participant" do
      expect(teleconsult.joinable_by?(create(:patient))).to be(false)
    end

    it "is false for a nil user" do
      expect(teleconsult.joinable_by?(nil)).to be(false)
    end

    it "is false before the join window opens" do
      appt = teleconsult(scheduled_start: 3.hours.from_now,
                         scheduled_end: 3.hours.from_now + 30.minutes)
      expect(appt.joinable_by?(patient)).to be(false)
    end

    it "is false after the grace period ends" do
      appt = teleconsult(scheduled_start: 2.hours.ago, scheduled_end: 1.hour.ago)
      expect(appt.joinable_by?(patient)).to be(false)
    end

    it "is false when unpaid" do
      appt = teleconsult(payment_status: :unpaid)
      expect(appt.joinable_by?(patient)).to be(false)
    end

    it "is false when not yet confirmed" do
      appt = teleconsult(status: :pending_payment, payment_status: :unpaid)
      expect(appt.joinable_by?(patient)).to be(false)
    end

    it "is false for in-person appointments" do
      start = 2.minutes.from_now
      appt = create(:appointment, doctor: doctor, patient: patient,
                                  status: :confirmed, payment_status: :partial_paid,
                                  scheduled_start: start, scheduled_end: start + 30.minutes)
      expect(appt.joinable_by?(patient)).to be(false)
    end
  end
end
