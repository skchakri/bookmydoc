module Patients
  class MedicalHistoryController < ApplicationController
    before_action :require_login
    before_action :require_patient

    def index
      @medical_conditions = current_user.medical_conditions.order(created_at: :desc)
      @medications = current_user.medications.order(created_at: :desc)
      @prescriptions = current_user.prescriptions.order(prescribed_date: :desc)
      @medical_reports = current_user.medical_reports.order(report_date: :desc)

      audit_log(action: 'view_medical_history')
    end

    def create_condition
      @condition = current_user.medical_conditions.new(condition_params)

      if @condition.save
        flash[:notice] = "Medical condition added successfully"
      else
        flash[:alert] = "Failed to add condition: #{@condition.errors.full_messages.join(', ')}"
      end

      redirect_to patients_medical_history_path
    end

    def update_condition
      @condition = current_user.medical_conditions.find(params[:id])

      if @condition.update(condition_params)
        flash[:notice] = "Medical condition updated successfully"
      else
        flash[:alert] = "Failed to update condition: #{@condition.errors.full_messages.join(', ')}"
      end

      redirect_to patients_medical_history_path
    end

    def destroy_condition
      @condition = current_user.medical_conditions.find(params[:id])
      @condition.destroy

      flash[:notice] = "Medical condition removed"
      redirect_to patients_medical_history_path
    end

    def create_medication
      @medication = current_user.medications.new(medication_params)

      if @medication.save
        flash[:notice] = "Medication added successfully"
      else
        flash[:alert] = "Failed to add medication: #{@medication.errors.full_messages.join(', ')}"
      end

      redirect_to patients_medical_history_path
    end

    def update_medication
      @medication = current_user.medications.find(params[:id])

      if @medication.update(medication_params)
        flash[:notice] = "Medication updated successfully"
      else
        flash[:alert] = "Failed to update medication: #{@medication.errors.full_messages.join(', ')}"
      end

      redirect_to patients_medical_history_path
    end

    def destroy_medication
      @medication = current_user.medications.find(params[:id])
      @medication.destroy

      flash[:notice] = "Medication removed"
      redirect_to patients_medical_history_path
    end

    def create_prescription
      @prescription = current_user.prescriptions.new(prescription_params)

      if @prescription.save
        flash[:notice] = "Prescription uploaded successfully"
      else
        flash[:alert] = "Failed to upload prescription: #{@prescription.errors.full_messages.join(', ')}"
      end

      redirect_to patients_medical_history_path
    end

    def destroy_prescription
      @prescription = current_user.prescriptions.find(params[:id])
      @prescription.destroy

      flash[:notice] = "Prescription removed"
      redirect_to patients_medical_history_path
    end

    def create_report
      @report = current_user.medical_reports.new(report_params)
      @report.uploaded_by = "Self"

      if @report.save
        flash[:notice] = "Medical report uploaded successfully"
      else
        flash[:alert] = "Failed to upload report: #{@report.errors.full_messages.join(', ')}"
      end

      redirect_to patients_medical_history_path
    end

    def destroy_report
      @report = current_user.medical_reports.find(params[:id])
      @report.destroy

      flash[:notice] = "Medical report removed"
      redirect_to patients_medical_history_path
    end

    private

    def condition_params
      params.require(:patient_medical_condition).permit(:condition_name, :diagnosed_date, :is_ongoing, :notes)
    end

    def medication_params
      params.require(:patient_medication).permit(:medication_name, :dosage, :frequency, :prescribed_by, :prescribed_date, :is_current, :notes)
    end

    def prescription_params
      params.require(:patient_prescription).permit(:prescribed_by, :prescribed_date, :notes, :prescription_file)
    end

    def report_params
      params.require(:patient_medical_report).permit(:report_type, :report_date, :notes, :report_file)
    end
  end
end
