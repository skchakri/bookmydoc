class DoctorBlockedSlot < ApplicationRecord
  belongs_to :doctor, class_name: 'User', foreign_key: :doctor_id

  validates :start_time, :end_time, :reason, presence: true
  validate :end_time_after_start_time
  validate :doctor_must_be_doctor_role

  scope :today, -> { where(start_time: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :upcoming, -> { where('start_time >= ?', Time.current).order(start_time: :asc) }

  def duration_minutes
    ((end_time - start_time) / 60).to_i
  end

  private

  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end

  def doctor_must_be_doctor_role
    errors.add(:doctor, "must have doctor role") unless doctor&.doctor?
  end
end
