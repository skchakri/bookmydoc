require 'rails_helper'

RSpec.describe 'Appointment queue status', type: :request do
  let(:doctor) { create(:user, :doctor) }
  let(:patient) { create(:user, :patient) }
  let(:other_patient) { create(:user, :patient) }
  let(:day) { Time.current.beginning_of_day }

  let!(:earlier_appointment) do
    create(:appointment, doctor: doctor, patient: other_patient,
                         scheduled_start: day + 9.hours, scheduled_end: day + 9.hours + 15.minutes)
  end
  let!(:appointment) do
    create(:appointment, doctor: doctor, patient: patient,
                         scheduled_start: day + 10.hours, scheduled_end: day + 10.hours + 15.minutes)
  end

  def login_as(user)
    post login_path, params: { phone_number: user.phone_number, password: 'password123' }
  end

  describe 'GET /appointments/:id/queue_status' do
    it 'shows the patient their own queue position without other patients\' details' do
      login_as(patient)
      get queue_status_appointment_path(appointment)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('#2')
      expect(response.body).to include('1 patient ahead of you')
      expect(response.body).not_to include(other_patient.full_name)
      expect(response.body).not_to include(other_patient.phone_number)
    end

    it 'allows the doctor of the appointment' do
      login_as(doctor)
      get queue_status_appointment_path(appointment)

      expect(response).to have_http_status(:ok)
    end

    it 'forbids a patient who is not on the appointment' do
      login_as(other_patient)
      get queue_status_appointment_path(appointment)

      expect(response).to have_http_status(:forbidden)
    end

    it 'requires login' do
      get queue_status_appointment_path(appointment)

      expect(response).to redirect_to(login_path)
    end
  end
end
