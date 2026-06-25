class Doctor < ApplicationRecord
  belongs_to :user
  has_many :doctor_organizations
  has_many :organizations, through: :doctor_organizations
  has_many :appointments, foreign_key: :doctor_id, class_name: 'Appointment'

  # Callbacks
  before_validation :generate_slug, if: -> { slug.blank? }

  # Encrypt PII at rest. Deterministic mode is required so the uniqueness
  # validation's `WHERE aadhar_number = ?` lookup keeps working (equal
  # plaintext must encrypt to equal ciphertext). Length/presence validate the
  # decrypted plaintext attribute, so they are unaffected.
  encrypts :aadhar_number, deterministic: true

  # Validations
  validates :aadhar_number, presence: true, uniqueness: true, length: { is: 12 }
  validates :medical_license_number, presence: true, uniqueness: true
  validates :specialization, presence: true
  validates :consultation_fee_initial, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :consultation_fee_due, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :slug, uniqueness: true, allow_nil: true

  # Scopes
  scope :by_specialization, ->(spec) { where(specialization: spec) }

  # Delegations to user for common fields
  delegate :full_name, :phone_number, :email, :location_city, :location_pin_code,
           :latitude, :longitude, :address, :is_verified, to: :user

  # Instance methods
  def to_param
    slug.presence || id.to_s
  end

  private

  def generate_slug
    return unless user && user.full_name.present?

    base_slug = user.full_name.parameterize
    candidate_slug = base_slug
    counter = 1

    # Ensure uniqueness by appending a number if needed
    while Doctor.where(slug: candidate_slug).where.not(id: id).exists?
      candidate_slug = "#{base_slug}-#{counter}"
      counter += 1
    end

    self.slug = candidate_slug
  end
end
