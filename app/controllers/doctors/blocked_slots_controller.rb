module Doctors
  class BlockedSlotsController < ApplicationController
    before_action :require_login
    before_action :require_doctor

    def create
      @blocked_slot = current_user.blocked_slots.new(blocked_slot_params)

      if @blocked_slot.save
        audit_log(action: 'create_blocked_slot', target: @blocked_slot)

        respond_to do |format|
          format.html do
            flash[:notice] = "Blocked slot created successfully"
            redirect_to appointments_path(filter: 'today')
          end
          format.json { render json: { success: true, blocked_slot: @blocked_slot } }
        end
      else
        respond_to do |format|
          format.html do
            flash[:alert] = "Failed to create blocked slot: #{@blocked_slot.errors.full_messages.join(', ')}"
            redirect_to appointments_path(filter: 'today')
          end
          format.json { render json: { success: false, errors: @blocked_slot.errors.full_messages }, status: :unprocessable_entity }
        end
      end
    end

    def destroy
      @blocked_slot = current_user.blocked_slots.find(params[:id])
      @blocked_slot.destroy

      audit_log(action: 'delete_blocked_slot', target: @blocked_slot)

      respond_to do |format|
        format.html do
          flash[:notice] = "Blocked slot removed"
          redirect_to appointments_path(filter: 'today')
        end
        format.json { render json: { success: true } }
      end
    end

    private

    def blocked_slot_params
      params.require(:doctor_blocked_slot).permit(:start_time, :end_time, :reason, :notes)
    end
  end
end
