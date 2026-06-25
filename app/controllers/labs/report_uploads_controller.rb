module Labs
  class ReportUploadsController < ApplicationController
    before_action :require_login
    before_action :require_lab

    def index
      # Scope to reports this lab actually uploaded (by id, not a shared
      # display-name string) so two labs with the same name cannot see each
      # other's uploads.
      @uploaded_reports = PatientMedicalReport.where(uploaded_by_lab_id: current_user.id)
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
        redirect_to new_labs_report_upload_path and return
      end

      @report = patient.medical_reports.new(report_params)
      @report.uploaded_by = current_user.full_name
      @report.uploaded_by_lab = current_user

      if @report.save
        # Automatically analyze the report with AI
        analysis_result = ReportAnalysisService.new(@report).analyze_and_summarize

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

        success_message = "Report uploaded successfully and patient has been notified"
        success_message += ". AI analysis completed." if analysis_result[:success]

        flash[:notice] = success_message
        redirect_to labs_report_uploads_path
      else
        flash[:alert] = "Failed to upload report: #{@report.errors.full_messages.join(', ')}"
        render :new, status: :unprocessable_entity
      end
    end

    def analyze
      @report = PatientMedicalReport.find(params[:id])

      # Verify this lab uploaded the report
      unless @report.uploaded_by_lab_id == current_user.id
        flash[:alert] = "You can only analyze reports you uploaded"
        redirect_to labs_report_uploads_path and return
      end

      result = ReportAnalysisService.new(@report).analyze_and_summarize

      if result[:success]
        flash[:notice] = "Report analyzed successfully!"
      else
        flash[:alert] = "Analysis failed: #{result[:error]}"
      end

      redirect_to labs_report_uploads_path
    end

    private

    def report_params
      params.require(:patient_medical_report).permit(:report_type, :report_date, :notes, :report_file)
    end

    def require_lab
      unless current_user.lab?
        flash[:alert] = "Access denied. This area is for labs only."
        redirect_to root_path
      end
    end
  end
end
