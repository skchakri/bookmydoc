require 'rails_helper'

RSpec.describe 'Medical downloads', type: :request do
  let(:owner)        { create(:user, :patient) }
  let(:other_patient) { create(:user, :patient) }
  let(:treating_doctor) { create(:user, :doctor) }
  let(:other_doctor)    { create(:user, :doctor) }
  let(:admin)        { create(:user, :admin) }

  def login_as(user)
    post login_path, params: { phone_number: user.phone_number, password: 'password123' }
  end

  shared_examples 'an ownership-gated download' do
    it 'lets the owning patient download the file' do
      login_as(owner)
      get path

      expect(response).to have_http_status(:ok)
      expect(response.body).to be_present
    end

    it 'forbids another patient' do
      login_as(other_patient)
      get path

      expect(response).to have_http_status(:forbidden)
    end

    it 'allows an admin' do
      login_as(admin)
      get path

      expect(response).to have_http_status(:ok)
    end

    it 'redirects an unauthenticated visitor to login' do
      get path

      expect(response).to redirect_to(login_path)
    end
  end

  describe 'GET /downloads/report/:id' do
    let!(:record) { create(:patient_medical_report, patient: owner) }
    let(:path) { download_report_path(record) }

    it_behaves_like 'an ownership-gated download'

    it 'forbids a doctor with no appointment with the patient' do
      login_as(other_doctor)
      get path
      expect(response).to have_http_status(:forbidden)
    end

    it 'allows a doctor who treats the patient' do
      create(:appointment, doctor: treating_doctor, patient: owner)
      login_as(treating_doctor)
      get path
      expect(response).to have_http_status(:ok)
    end

    it 'allows the lab that uploaded the report' do
      lab = create(:user, :lab)
      record.update!(uploaded_by_lab: lab)
      login_as(lab)
      get path
      expect(response).to have_http_status(:ok)
    end

    it 'forbids an unrelated lab' do
      record.update!(uploaded_by_lab: create(:user, :lab))
      login_as(create(:user, :lab))
      get path
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'GET /downloads/prescription/:id' do
    let!(:record) { create(:patient_prescription, patient: owner) }
    let(:path) { download_prescription_path(record) }

    it_behaves_like 'an ownership-gated download'

    it 'allows a doctor who treats the patient' do
      create(:appointment, doctor: treating_doctor, patient: owner)
      login_as(treating_doctor)
      get path
      expect(response).to have_http_status(:ok)
    end

    it 'forbids a doctor with no appointment with the patient' do
      login_as(other_doctor)
      get path
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'GET /downloads/test_result/:id' do
    let!(:record) { create(:test_result_upload, uploaded_by_patient: owner) }
    let(:path) { download_test_result_path(record) }

    it_behaves_like 'an ownership-gated download'

    it 'allows a doctor who treats the patient' do
      create(:appointment, doctor: treating_doctor, patient: owner)
      login_as(treating_doctor)
      get path
      expect(response).to have_http_status(:ok)
    end

    it 'forbids a doctor with no appointment with the patient' do
      login_as(other_doctor)
      get path
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'GET /downloads/appointment_screenshot/:id' do
    let!(:appointment) { create(:appointment, doctor: treating_doctor, patient: owner) }
    let(:path) { download_appointment_screenshot_path(appointment) }

    before do
      appointment.screenshot_attachment.attach(
        io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
        filename: 'screenshot.pdf',
        content_type: 'application/pdf'
      )
    end

    it 'lets the appointment patient download the screenshot' do
      login_as(owner)
      get path
      expect(response).to have_http_status(:ok)
    end

    it 'lets the appointment doctor download the screenshot' do
      login_as(treating_doctor)
      get path
      expect(response).to have_http_status(:ok)
    end

    it 'forbids an unrelated patient' do
      login_as(other_patient)
      get path
      expect(response).to have_http_status(:forbidden)
    end

    it 'forbids an unrelated doctor' do
      login_as(other_doctor)
      get path
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'missing attachment' do
    it 'returns 404 when the record has no file attached' do
      report = create(:patient_medical_report, patient: owner)
      report.report_file.purge
      login_as(owner)
      get download_report_path(report)

      expect(response).to have_http_status(:not_found)
    end
  end
end
