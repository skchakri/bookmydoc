require 'rails_helper'

RSpec.describe "Teleconsultation", type: :request do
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

  describe "GET /appointments/new" do
    it "renders the booking form with a teleconsultation option for a patient" do
      login_as(patient)

      get new_appointment_path(doctor_id: doctor.id)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Video consultation")
      expect(response.body).to include("appointment[appointment_type]")
    end
  end

  describe "GET /appointments/:id/consult" do
    it "renders the video room for the booked patient when joinable" do
      appt = teleconsult
      login_as(patient)

      get consult_appointment_path(appt)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(appt.room_token)
      expect(response.body).to include("Consultation with")
    end

    it "renders the video room for the assigned doctor when joinable" do
      appt = teleconsult
      login_as(doctor)

      get consult_appointment_path(appt)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(appt.room_token)
    end

    it "redirects a non-participant back to the appointment" do
      appt = teleconsult
      login_as(create(:patient))

      get consult_appointment_path(appt)

      expect(response).to redirect_to(appointment_path(appt))
    end

    it "redirects when the appointment is unpaid" do
      appt = teleconsult(payment_status: :unpaid)
      login_as(patient)

      get consult_appointment_path(appt)

      expect(response).to redirect_to(appointment_path(appt))
      follow_redirect!
      expect(response.body).to include("Complete payment")
    end

    it "redirects when outside the join window" do
      appt = teleconsult(scheduled_start: 3.hours.from_now,
                         scheduled_end: 3.hours.from_now + 30.minutes)
      login_as(patient)

      get consult_appointment_path(appt)

      expect(response).to redirect_to(appointment_path(appt))
    end

    it "redirects for an in-person appointment" do
      appt = create(:appointment, doctor: doctor, patient: patient,
                                  status: :confirmed, payment_status: :partial_paid,
                                  scheduled_start: start, scheduled_end: start + 30.minutes)
      login_as(patient)

      get consult_appointment_path(appt)

      expect(response).to redirect_to(appointment_path(appt))
    end

    it "requires login" do
      appt = teleconsult

      get consult_appointment_path(appt)

      expect(response).to redirect_to(login_path)
    end
  end

  describe "PATCH /appointments/:id (consultation notes + prescription)" do
    it "lets the assigned doctor save notes and prescription to the health record" do
      appt = teleconsult
      login_as(doctor)

      patch appointment_path(appt), params: {
        appointment: {
          doctor_notes: "Reviewed symptoms over video.",
          prescription: "Paracetamol 500mg twice daily for 3 days."
        }
      }

      appt.reload
      expect(appt.doctor_notes).to eq("Reviewed symptoms over video.")
      expect(appt.prescription).to eq("Paracetamol 500mg twice daily for 3 days.")
    end

    it "does not let a patient set the prescription" do
      appt = teleconsult
      login_as(patient)

      patch appointment_path(appt), params: {
        appointment: { prescription: "self-prescribed" }
      }

      expect(appt.reload.prescription).to be_blank
    end
  end
end
