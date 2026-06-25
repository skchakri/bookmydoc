class MedicalDownloadsController < ApplicationController
  before_action :require_login

  # Sensitive Active Storage blobs (lab reports, prescriptions, test results,
  # appointment screenshots) are streamed through these actions so ownership is
  # enforced on every request. The bare `rails_blob_path` route only validates
  # the signed id, not who is asking, so a shared/guessed link would otherwise
  # leak one patient's records to another.

  def report
    report = PatientMedicalReport.find(params[:id])
    return head :forbidden unless can_access_report?(report)

    stream(report.report_file, log: "download_report", target: report)
  end

  def prescription
    prescription = PatientPrescription.find(params[:id])
    return head :forbidden unless can_access_prescription?(prescription)

    stream(prescription.prescription_file, log: "download_prescription", target: prescription)
  end

  def test_result
    upload = TestResultUpload.find(params[:id])
    return head :forbidden unless can_access_test_result?(upload)

    stream(upload.file, log: "download_test_result", target: upload)
  end

  def appointment_screenshot
    appointment = Appointment.find(params[:id])
    return head :forbidden unless can_access_appointment?(appointment)

    stream(appointment.screenshot_attachment, log: "download_appointment_screenshot", target: appointment)
  end

  private

  def stream(attachment, log:, target:)
    return head :not_found unless attachment.attached?

    audit_log(action: log, target: target)
    disposition = params[:disposition] == "inline" ? "inline" : "attachment"
    send_data attachment.download,
              filename: attachment.filename.to_s,
              type: attachment.content_type,
              disposition: disposition
  end

  def can_access_report?(report)
    current_admin? ||
      report.patient_id == current_user.id ||
      report.uploaded_by_lab_id == current_user.id ||
      doctor_treats?(report.patient_id)
  end

  def can_access_prescription?(prescription)
    current_admin? ||
      prescription.patient_id == current_user.id ||
      doctor_treats?(prescription.patient_id)
  end

  def can_access_test_result?(upload)
    current_admin? ||
      upload.uploaded_by_patient_id == current_user.id ||
      doctor_treats?(upload.uploaded_by_patient_id)
  end

  def can_access_appointment?(appointment)
    current_admin? ||
      appointment.patient_id == current_user.id ||
      appointment.doctor_id == current_user.id
  end

  # A doctor may access a patient's records only when they have an appointment
  # with that patient.
  def doctor_treats?(patient_id)
    return false unless current_doctor?

    Appointment.where(doctor_id: current_user.id, patient_id: patient_id).exists?
  end
end
