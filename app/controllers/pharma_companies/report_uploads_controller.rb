module PharmaCompanies
  class ReportUploadsController < ApplicationController
    before_action :require_login
    before_action :require_pharma_company

    def index
      @uploaded_reports = PatientMedicalReport.where(uploaded_by: current_user.full_name)
                                              .order(created_at: :desc)
                                              .page(params[:page]).per(20)

      audit_log(action: 'view_uploaded_reports')
    end

    def new
      @report = PatientMedicalReport.new
    end

    def create
      # Find patient by phone number or email
      patient = User.patient.find_by(phone_number: params[:patient_identifier]) ||
                User.patient.find_by(email: params[:patient_identifier])

      unless patient
        flash[:alert] = "Patient not found with the provided phone number or email"
        redirect_to new_pharma_companies_report_upload_path and return
      end

      @report = patient.medical_reports.new(report_params)
      @report.uploaded_by = current_user.full_name

      if @report.save
        # Notify patient
        Notification.create!(
          user: patient,
          title: "New Medical Report Uploaded",
          body: "A #{@report.report_type} report has been uploaded by #{current_user.full_name} dated #{@report.report_date.strftime('%B %d, %Y')}",
          metadata: {
            report_id: @report.id,
            uploaded_by: current_user.full_name,
            action: 'report_uploaded'
          }
        )

        # Notify doctors if they requested the report (we'll check recent appointments)
        recent_appointments = patient.patient_appointments
                                     .where('scheduled_start >= ?', 30.days.ago)
                                     .includes(:doctor)

        recent_appointments.each do |appointment|
          Notification.create!(
            user: appointment.doctor,
            title: "Patient Report Uploaded",
            body: "A medical report for your patient #{patient.full_name} has been uploaded by #{current_user.full_name}",
            metadata: {
              report_id: @report.id,
              patient_id: patient.id,
              action: 'patient_report_uploaded'
            }
          )
        end

        audit_log(action: 'upload_patient_report', target: @report, metadata: { patient_id: patient.id })

        flash[:notice] = "Report uploaded successfully and patient has been notified"
        redirect_to pharma_companies_report_uploads_path
      else
        flash[:alert] = "Failed to upload report: #{@report.errors.full_messages.join(', ')}"
        render :new, status: :unprocessable_entity
      end
    end

    private

    def report_params
      params.require(:patient_medical_report).permit(:report_type, :report_date, :notes, :report_file)
    end

    def require_pharma_company
      unless current_user.pharma_company?
        flash[:alert] = "Access denied. This area is for pharma companies only."
        redirect_to root_path
      end
    end
  end
end
