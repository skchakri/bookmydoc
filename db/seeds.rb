# Clear existing data
puts "Clearing existing data..."
Message.delete_all
Review.delete_all
Award.delete_all
UnavailableDate.delete_all
AuditLog.delete_all
Notification.delete_all
TestResultUpload.delete_all
TestOrder.delete_all
Appointment.delete_all
AppointmentSlot.delete_all
SymptomReport.delete_all
PharmacyOrderItem.delete_all
PharmacyOrder.delete_all
DoctorOrganization.delete_all
PatientMedicalReport.delete_all
PatientSurgery.delete_all
PatientAllergy.delete_all
PatientMedication.delete_all
PatientMedicalCondition.delete_all
Patient.delete_all
Doctor.delete_all
Lab.delete_all
Pharmacy.delete_all
Organization.delete_all
User.delete_all

puts "Creating users..."

# Create Admin User
admin = User.create!(
  full_name: "Admin User",
  phone_number: "+919999999999",
  email: "admin@bookmydoc.in",
  password: "password123",
  password_confirmation: "password123",
  role: :admin,
  location_city: "Mumbai",
  location_pin_code: "400001",
  latitude: 19.0760,
  longitude: 72.8777,
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Admin created: #{admin.phone_number} / password123"

# Create Doctor 1 - Cardiologist in Mumbai
doctor1 = User.create!(
  full_name: "Dr. Rajesh Kumar",
  phone_number: "+919876543210",
  email: "rajesh.kumar@bookmydoc.in",
  password: "doctor123",
  password_confirmation: "doctor123",
  role: :doctor,
  specialization: "Cardiologist",
  location_city: "Mumbai",
  location_pin_code: "400050",
  latitude: 19.0596,
  longitude: 72.8295,
  consultation_fee_initial: 500,
  consultation_fee_due: 1500,
  clinic_address: "Heart Care Clinic, Bandra West, Mumbai - 400050",
  about_bio: "Experienced cardiologist with 15+ years of practice. Specializing in heart disease prevention and treatment.",
  medical_registration_number: "MH-12345",
  aadhaar_number: "1234-5678-9012",
  years_of_experience: 15,
  is_verified: true,
  phone_verified_at: Time.current,
  aadhaar_verified_at: Time.current
)

puts "✓ Doctor 1 created: #{doctor1.full_name} (#{doctor1.specialization})"
puts "  Phone: #{doctor1.phone_number} / password: doctor123"

# Create Doctor 2 - ENT Specialist in Delhi
doctor2 = User.create!(
  full_name: "Dr. Priya Sharma",
  phone_number: "+919876543211",
  email: "priya.sharma@bookmydoc.in",
  password: "doctor123",
  password_confirmation: "doctor123",
  role: :doctor,
  specialization: "ENT",
  location_city: "Delhi",
  location_pin_code: "110001",
  latitude: 28.6139,
  longitude: 77.2090,
  consultation_fee_initial: 300,
  consultation_fee_due: 700,
  clinic_address: "ENT Care Center, Connaught Place, New Delhi - 110001",
  about_bio: "ENT specialist with expertise in ear, nose, and throat disorders. Committed to providing quality care.",
  medical_registration_number: "DL-67890",
  aadhaar_number: "9876-5432-1098",
  years_of_experience: 10,
  is_verified: true,
  phone_verified_at: Time.current,
  aadhaar_verified_at: Time.current
)

puts "✓ Doctor 2 created: #{doctor2.full_name} (#{doctor2.specialization})"
puts "  Phone: #{doctor2.phone_number} / password: doctor123"

# Create Doctor 3 - Dermatologist in Mumbai
doctor3 = User.create!(
  full_name: "Dr. Anita Desai",
  phone_number: "+919876543212",
  email: "anita.desai@bookmydoc.in",
  password: "doctor123",
  password_confirmation: "doctor123",
  role: :doctor,
  specialization: "Dermatologist",
  location_city: "Mumbai",
  location_pin_code: "400060",
  latitude: 19.0728,
  longitude: 72.8826,
  consultation_fee_initial: 400,
  consultation_fee_due: 800,
  clinic_address: "Skin Care Clinic, Andheri East, Mumbai - 400060",
  about_bio: "Dermatologist specializing in skin, hair, and nail conditions. Expert in cosmetic dermatology.",
  medical_registration_number: "MH-34567",
  aadhaar_number: "2345-6789-0123",
  years_of_experience: 8,
  is_verified: true,
  phone_verified_at: Time.current,
  aadhaar_verified_at: Time.current
)

puts "✓ Doctor 3 created: #{doctor3.full_name} (#{doctor3.specialization})"
puts "  Phone: #{doctor3.phone_number} / password: doctor123"

# Create Patient 1
patient1 = User.create!(
  full_name: "Amit Patel",
  phone_number: "+919123456789",
  email: "amit.patel@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Mumbai",
  location_pin_code: "400070",
  latitude: 19.1197,
  longitude: 72.9081,
  address: "123 Marine Drive, Mumbai - 400070",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 1 created: #{patient1.full_name}"
puts "  Phone: #{patient1.phone_number} / password: patient123"

# Create Patient 2
patient2 = User.create!(
  full_name: "Sneha Reddy",
  phone_number: "+919123456788",
  email: "sneha.reddy@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110021",
  latitude: 28.5355,
  longitude: 77.3910,
  address: "456 Defence Colony, Delhi - 110021",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 2 created: #{patient2.full_name}"
puts "  Phone: #{patient2.phone_number} / password: patient123"

# Create Patient 3
patient3 = User.create!(
  full_name: "Rahul Verma",
  phone_number: "+919123456787",
  email: "rahul.verma@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Mumbai",
  location_pin_code: "400080",
  latitude: 19.0895,
  longitude: 72.8634,
  address: "789 Powai, Mumbai - 400080",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 3 created: #{patient3.full_name}"
puts "  Phone: #{patient3.phone_number} / password: patient123"

# Create Patient 4
patient4 = User.create!(
  full_name: "Priya Mehta",
  phone_number: "+919123456786",
  email: "priya.mehta@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110019",
  latitude: 28.5494,
  longitude: 77.2500,
  address: "12 Vasant Vihar, Delhi - 110019",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 4 created: #{patient4.full_name}"
puts "  Phone: #{patient4.phone_number} / password: patient123"

# Create Patient 5
patient5 = User.create!(
  full_name: "Vikram Singh",
  phone_number: "+919123456785",
  email: "vikram.singh@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110024",
  latitude: 28.5562,
  longitude: 77.1000,
  address: "45 Hauz Khas, Delhi - 110024",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 5 created: #{patient5.full_name}"
puts "  Phone: #{patient5.phone_number} / password: patient123"

# Create Patient 6
patient6 = User.create!(
  full_name: "Anjali Kapoor",
  phone_number: "+919123456784",
  email: "anjali.kapoor@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110016",
  latitude: 28.5355,
  longitude: 77.2644,
  address: "78 Lajpat Nagar, Delhi - 110016",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 6 created: #{patient6.full_name}"
puts "  Phone: #{patient6.phone_number} / password: patient123"

# Create Patient 7
patient7 = User.create!(
  full_name: "Rohan Malhotra",
  phone_number: "+919123456783",
  email: "rohan.malhotra@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110003",
  latitude: 28.6448,
  longitude: 77.2167,
  address: "23 Karol Bagh, Delhi - 110003",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 7 created: #{patient7.full_name}"
puts "  Phone: #{patient7.phone_number} / password: patient123"

# Create Patient 8
patient8 = User.create!(
  full_name: "Kavita Joshi",
  phone_number: "+919123456782",
  email: "kavita.joshi@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110007",
  latitude: 28.6304,
  longitude: 77.2177,
  address: "56 Rajendra Place, Delhi - 110007",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 8 created: #{patient8.full_name}"
puts "  Phone: #{patient8.phone_number} / password: patient123"

# Create Patient 9
patient9 = User.create!(
  full_name: "Arjun Nair",
  phone_number: "+919123456781",
  email: "arjun.nair@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110025",
  latitude: 28.5383,
  longitude: 77.2892,
  address: "89 Nehru Place, Delhi - 110025",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 9 created: #{patient9.full_name}"
puts "  Phone: #{patient9.phone_number} / password: patient123"

# Create Patient 10
patient10 = User.create!(
  full_name: "Neha Gupta",
  phone_number: "+919123456780",
  email: "neha.gupta@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Delhi",
  location_pin_code: "110012",
  latitude: 28.6692,
  longitude: 77.4538,
  address: "34 Mayur Vihar, Delhi - 110012",
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Patient 10 created: #{patient10.full_name}"
puts "  Phone: #{patient10.phone_number} / password: patient123"

# Create Awards for Doctors
puts "\nCreating doctor awards..."

Award.create!(
  doctor: doctor1,
  title: "Best Cardiologist Award 2022",
  issuing_organization: "Indian Medical Association",
  date_received: Date.new(2022, 11, 15),
  description: "Awarded for outstanding service in cardiology and patient care"
)

Award.create!(
  doctor: doctor1,
  title: "Excellence in Cardiac Care",
  issuing_organization: "Mumbai Medical Society",
  date_received: Date.new(2023, 8, 20),
  description: "Recognition for excellence in cardiac care and research"
)

Award.create!(
  doctor: doctor2,
  title: "Outstanding ENT Specialist",
  issuing_organization: "Delhi Medical Council",
  date_received: Date.new(2023, 5, 10),
  description: "Award for exceptional work in ENT treatments and surgeries"
)

Award.create!(
  doctor: doctor3,
  title: "Best Dermatologist Award",
  issuing_organization: "Indian Dermatology Association",
  date_received: Date.new(2021, 12, 5),
  description: "Excellence in dermatological care and cosmetic treatments"
)

puts "✓ Awards created for doctors"

# Create Unavailable Dates
puts "\nCreating unavailable dates..."

# Doctor 1 unavailable on next Sunday
next_sunday = Date.today + (7 - Date.today.wday).days
UnavailableDate.create!(
  doctor: doctor1,
  date: next_sunday,
  reason: "Personal leave"
)

# Doctor 2 unavailable on a specific date
UnavailableDate.create!(
  doctor: doctor2,
  date: 10.days.from_now.to_date,
  reason: "Attending medical conference"
)

puts "✓ Unavailable dates created"

# Create Appointment Slots for Doctor 1
puts "\nCreating appointment slots..."

# Monday to Friday, 9 AM to 12 PM
(0..14).each do |day_offset|
  date = Date.today + day_offset.days
  next if date.saturday? || date.sunday?
  next if UnavailableDate.exists?(doctor: doctor1, date: date)

  doctor1.appointment_slots.create!(
    start_time: date.to_time.change(hour: 9, min: 0),
    end_time: date.to_time.change(hour: 12, min: 0),
    frequency_minutes: 15,
    is_open: true
  )

  # Afternoon slot: 3 PM to 6 PM
  doctor1.appointment_slots.create!(
    start_time: date.to_time.change(hour: 15, min: 0),
    end_time: date.to_time.change(hour: 18, min: 0),
    frequency_minutes: 15,
    is_open: true
  )
end

puts "✓ Created appointment slots for Dr. #{doctor1.full_name}"

# Create Appointment Slots for Doctor 2
(0..14).each do |day_offset|
  date = Date.today + day_offset.days
  next if date.saturday? || date.sunday?
  next if UnavailableDate.exists?(doctor: doctor2, date: date)

  doctor2.appointment_slots.create!(
    start_time: date.to_time.change(hour: 10, min: 0),
    end_time: date.to_time.change(hour: 13, min: 0),
    frequency_minutes: 20,
    is_open: true
  )

  # Evening slot: 4 PM to 7 PM
  doctor2.appointment_slots.create!(
    start_time: date.to_time.change(hour: 16, min: 0),
    end_time: date.to_time.change(hour: 19, min: 0),
    frequency_minutes: 20,
    is_open: true
  )
end

puts "✓ Created appointment slots for Dr. #{doctor2.full_name}"

# Create Appointment Slots for Doctor 3
(0..14).each do |day_offset|
  date = Date.today + day_offset.days
  next if date.saturday? || date.sunday?

  doctor3.appointment_slots.create!(
    start_time: date.to_time.change(hour: 11, min: 0),
    end_time: date.to_time.change(hour: 14, min: 0),
    frequency_minutes: 30,
    is_open: true
  )

  # Evening slot: 5 PM to 8 PM
  doctor3.appointment_slots.create!(
    start_time: date.to_time.change(hour: 17, min: 0),
    end_time: date.to_time.change(hour: 20, min: 0),
    frequency_minutes: 30,
    is_open: true
  )
end

puts "✓ Created appointment slots for Dr. #{doctor3.full_name}"

# Create Symptom Reports
puts "\nCreating symptom reports..."

symptom_report1 = patient1.symptom_reports.create!(
  free_text_description: "I have been experiencing chest pain and shortness of breath for the past 2 days. Sometimes feel palpitations.",
  ai_predicted_condition: "Possible cardiac condition",
  ai_recommended_specializations: ["Cardiologist", "General Physician"]
)

puts "✓ Symptom report created for #{patient1.full_name}"

symptom_report2 = patient2.symptom_reports.create!(
  free_text_description: "Having severe sore throat, ear pain and difficulty swallowing. Also experiencing nasal congestion.",
  ai_predicted_condition: "Possible ENT related infection",
  ai_recommended_specializations: ["ENT", "General Physician"]
)

puts "✓ Symptom report created for #{patient2.full_name}"

symptom_report3 = patient3.symptom_reports.create!(
  free_text_description: "Experiencing itchy rash on arms and legs. Red patches appearing. Started 3 days ago.",
  ai_predicted_condition: "Possible allergic reaction or dermatitis",
  ai_recommended_specializations: ["Dermatologist", "General Physician"]
)

puts "✓ Symptom report created for #{patient3.full_name}"

# Create Appointments
puts "\nCreating appointments..."

# Past completed appointment for patient1 with doctor1
past_appointment1 = Appointment.create!(
  doctor: doctor1,
  patient: patient1,
  scheduled_start: 7.days.ago.change(hour: 10, min: 0),
  scheduled_end: 7.days.ago.change(hour: 10, min: 30),
  status: :completed,
  payment_status: :paid,
  initial_fee_amount: doctor1.consultation_fee_initial,
  remaining_fee_amount: 0,
  doctor_notes: "Patient presented with chest discomfort. ECG normal. Recommended lifestyle changes and follow-up in 3 months. Prescribed aspirin 75mg daily.",
  patient_notes: "Felt chest pain occasionally"
)

puts "✓ Past appointment created (completed)"

# Past completed appointment for patient2 with doctor2
past_appointment2 = Appointment.create!(
  doctor: doctor2,
  patient: patient2,
  scheduled_start: 5.days.ago.change(hour: 16, min: 0),
  scheduled_end: 5.days.ago.change(hour: 16, min: 20),
  status: :completed,
  payment_status: :paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: 0,
  doctor_notes: "Diagnosed with acute pharyngitis. Prescribed antibiotics and anti-inflammatory medication. Advised to return if symptoms persist after 3 days.",
  patient_notes: "Throat pain and fever"
)

puts "✓ Past appointment 2 created (completed)"

# Upcoming confirmed appointment
upcoming_appointment1 = Appointment.create!(
  doctor: doctor1,
  patient: patient1,
  scheduled_start: 2.days.from_now.change(hour: 15, min: 0),
  scheduled_end: 2.days.from_now.change(hour: 15, min: 30),
  status: :confirmed,
  payment_status: :partial_paid,
  initial_fee_amount: doctor1.consultation_fee_initial,
  remaining_fee_amount: doctor1.consultation_fee_due,
  patient_notes: "Follow-up appointment for test results"
)

puts "✓ Upcoming appointment created (confirmed)"

# Today's appointments for Dr. Priya Sharma
today_appointment1 = Appointment.create!(
  doctor: doctor2,
  patient: patient2,
  scheduled_start: Time.current.change(hour: 10, min: 0),
  scheduled_end: Time.current.change(hour: 10, min: 20),
  status: :confirmed,
  payment_status: :partial_paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: doctor2.consultation_fee_due,
  patient_notes: "Sore throat and ear pain follow-up"
)

today_appointment2 = Appointment.create!(
  doctor: doctor2,
  patient: patient4,
  scheduled_start: Time.current.change(hour: 10, min: 20),
  scheduled_end: Time.current.change(hour: 10, min: 40),
  status: :confirmed,
  payment_status: :paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: 0,
  patient_notes: "Ear infection - persistent pain"
)

today_appointment3 = Appointment.create!(
  doctor: doctor2,
  patient: patient5,
  scheduled_start: Time.current.change(hour: 10, min: 40),
  scheduled_end: Time.current.change(hour: 11, min: 0),
  status: :confirmed,
  payment_status: :partial_paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: doctor2.consultation_fee_due,
  patient_notes: "Nasal congestion and sinus issues"
)

today_appointment4 = Appointment.create!(
  doctor: doctor2,
  patient: patient6,
  scheduled_start: Time.current.change(hour: 11, min: 0),
  scheduled_end: Time.current.change(hour: 11, min: 20),
  status: :confirmed,
  payment_status: :paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: 0,
  patient_notes: "Tonsillitis symptoms"
)

today_appointment5 = Appointment.create!(
  doctor: doctor2,
  patient: patient7,
  scheduled_start: Time.current.change(hour: 11, min: 20),
  scheduled_end: Time.current.change(hour: 11, min: 40),
  status: :confirmed,
  payment_status: :partial_paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: doctor2.consultation_fee_due,
  patient_notes: "Hearing problems in right ear"
)

today_appointment6 = Appointment.create!(
  doctor: doctor2,
  patient: patient8,
  scheduled_start: Time.current.change(hour: 16, min: 0),
  scheduled_end: Time.current.change(hour: 16, min: 20),
  status: :confirmed,
  payment_status: :paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: 0,
  patient_notes: "Throat pain and cough"
)

today_appointment7 = Appointment.create!(
  doctor: doctor2,
  patient: patient9,
  scheduled_start: Time.current.change(hour: 16, min: 20),
  scheduled_end: Time.current.change(hour: 16, min: 40),
  status: :confirmed,
  payment_status: :partial_paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: doctor2.consultation_fee_due,
  patient_notes: "Recurring ear infections"
)

today_appointment8 = Appointment.create!(
  doctor: doctor2,
  patient: patient10,
  scheduled_start: Time.current.change(hour: 16, min: 40),
  scheduled_end: Time.current.change(hour: 17, min: 0),
  status: :confirmed,
  payment_status: :paid,
  initial_fee_amount: doctor2.consultation_fee_initial,
  remaining_fee_amount: 0,
  patient_notes: "Nose bleeding issue"
)

puts "✓ Today's appointments created for Dr. Priya Sharma (8 appointments)"

# Upcoming appointment with doctor3
upcoming_appointment2 = Appointment.create!(
  doctor: doctor3,
  patient: patient3,
  scheduled_start: 3.days.from_now.change(hour: 17, min: 0),
  scheduled_end: 3.days.from_now.change(hour: 17, min: 30),
  status: :confirmed,
  payment_status: :partial_paid,
  initial_fee_amount: doctor3.consultation_fee_initial,
  remaining_fee_amount: doctor3.consultation_fee_due,
  patient_notes: "Skin rash consultation"
)

puts "✓ Upcoming appointment 2 created"

# Pending payment appointment
pending_appointment = Appointment.create!(
  doctor: doctor1,
  patient: patient3,
  scheduled_start: 1.day.from_now.change(hour: 9, min: 30),
  scheduled_end: 1.day.from_now.change(hour: 10, min: 0),
  status: :pending_payment,
  payment_status: :unpaid,
  initial_fee_amount: doctor1.consultation_fee_initial,
  remaining_fee_amount: doctor1.consultation_fee_due,
  patient_notes: "General checkup"
)

puts "✓ Pending payment appointment created"

# Create Test Orders
puts "\nCreating test orders..."

test_order1 = past_appointment1.test_orders.create!(
  doctor: doctor1,
  patient: patient1,
  description: "ECG, Lipid Profile, Complete Blood Count",
  message_to_patient: "Please get these tests done at any accredited lab and upload the reports. Fasting required for lipid profile (8-10 hours)."
)

puts "✓ Test order 1 created"

test_order2 = past_appointment2.test_orders.create!(
  doctor: doctor2,
  patient: patient2,
  description: "Throat Culture, CBC",
  message_to_patient: "Please get throat culture test done to confirm bacterial infection."
)

puts "✓ Test order 2 created"

test_order3 = upcoming_appointment2.test_orders.create!(
  doctor: doctor3,
  patient: patient3,
  description: "Allergy Patch Test",
  message_to_patient: "Please schedule an allergy patch test at our dermatology lab."
)

puts "✓ Test order 3 created"

# Note: TestResultUpload requires file attachments which need to be added manually
puts "\n✓ Test orders created (test result uploads require file attachments)"

# Create Reviews
puts "\nCreating reviews..."

Review.create!(
  doctor: doctor1,
  patient: patient1,
  rating: 5,
  comment: "Excellent doctor! Very thorough examination and clear explanation. Highly recommended for heart related issues."
)

Review.create!(
  doctor: doctor2,
  patient: patient2,
  rating: 4,
  comment: "Good consultation. Doctor was professional and treatment was effective. Clinic could be cleaner."
)

Review.create!(
  doctor: doctor3,
  patient: patient3,
  rating: 5,
  comment: "Best dermatologist in Mumbai! Very knowledgeable and explained everything clearly."
)

puts "✓ Reviews created"

# Create Messages
puts "\nCreating messages..."

# Conversation between patient1 and doctor1
Message.create!(
  sender: patient1,
  receiver: doctor1,
  content: "Hello Doctor, I wanted to ask about the medication you prescribed. Should I take it before or after meals?",
  read_at: 6.days.ago
)

Message.create!(
  sender: doctor1,
  receiver: patient1,
  content: "Hello Amit, please take the aspirin after meals to avoid stomach irritation. Also drink plenty of water.",
  read_at: 6.days.ago
)

Message.create!(
  sender: patient1,
  receiver: doctor1,
  content: "Thank you Doctor! One more question - can I exercise normally or should I rest?",
  read_at: 5.days.ago
)

Message.create!(
  sender: doctor1,
  receiver: patient1,
  content: "Light walking is fine, but avoid strenuous exercise until your follow-up appointment. Listen to your body.",
  read_at: nil  # Unread
)

# Conversation between patient2 and doctor2
Message.create!(
  sender: patient2,
  receiver: doctor2,
  content: "Dr. Sharma, my throat is feeling much better now. Thank you for the treatment!",
  read_at: 3.days.ago
)

Message.create!(
  sender: doctor2,
  receiver: patient2,
  content: "That's great to hear! Complete the full course of antibiotics even though you're feeling better. Take care!",
  read_at: 3.days.ago
)

# Unread message from patient3
Message.create!(
  sender: patient3,
  receiver: doctor3,
  content: "Hi Doctor, the rash is spreading. Should I come in earlier for the appointment?",
  read_at: nil
)

puts "✓ Messages created"

# Create Notifications
puts "\nCreating notifications..."

Notification.create!(
  user: patient1,
  title: "Upcoming Appointment Reminder",
  body: "You have an appointment with Dr. #{doctor1.full_name} on #{upcoming_appointment1.scheduled_start.strftime('%b %d, %Y at %I:%M %p')}",
  metadata: { appointment_id: upcoming_appointment1.id, action: 'reminder' }
)

Notification.create!(
  user: doctor1,
  title: "Test Order Pending",
  body: "Patient #{patient1.full_name} has pending test order results to upload",
  metadata: { test_order_id: test_order1.id, action: 'pending_upload' },
  read_at: 6.days.ago
)

Notification.create!(
  user: patient2,
  title: "Appointment Confirmed",
  body: "Your appointment with Dr. #{doctor2.full_name} is confirmed for today at 10:00 AM",
  metadata: { appointment_id: today_appointment1.id, action: 'confirmed' }
)

Notification.create!(
  user: doctor2,
  title: "New Review Received",
  body: "#{patient2.full_name} has left a review for your consultation",
  metadata: { review_id: Review.last.id, action: 'new_review' }
)

Notification.create!(
  user: patient3,
  title: "Test Order Created",
  body: "Dr. #{doctor3.full_name} has ordered tests for you. Please check the details.",
  metadata: { test_order_id: test_order3.id, action: 'new_test_order' }
)

Notification.create!(
  user: doctor3,
  title: "New Message",
  body: "You have a new message from #{patient3.full_name}",
  metadata: { message_id: Message.last.id, action: 'new_message' }
)

Notification.create!(
  user: patient3,
  title: "Appointment Pending Payment",
  body: "Your appointment with Dr. #{doctor1.full_name} is pending. Please complete the payment.",
  metadata: { appointment_id: pending_appointment.id, action: 'payment_pending' }
)

puts "✓ Notifications created"

# Create Audit Logs
puts "\nCreating audit logs..."

AuditLog.log(user: admin, action: 'verify_doctor', target: doctor1)
AuditLog.log(user: admin, action: 'verify_doctor', target: doctor2)
AuditLog.log(user: admin, action: 'verify_doctor', target: doctor3)
AuditLog.log(user: patient1, action: 'login')
AuditLog.log(user: doctor1, action: 'view_appointment', target: past_appointment1)
AuditLog.log(user: doctor1, action: 'complete_appointment', target: past_appointment1)
AuditLog.log(user: patient1, action: 'book_appointment', target: upcoming_appointment1)

puts "✓ Audit logs created"

# Summary
puts "\n" + "="*60
puts "SEED DATA SUMMARY"
puts "="*60
puts "\nLogin Credentials:"
puts "-"*60
puts "Admin:"
puts "  Phone: +919999999999"
puts "  Password: password123"
puts ""
puts "Doctor 1 (Cardiologist - Mumbai):"
puts "  Phone: +919876543210"
puts "  Password: doctor123"
puts "  Name: Dr. Rajesh Kumar"
puts ""
puts "Doctor 2 (ENT - Delhi):"
puts "  Phone: +919876543211"
puts "  Password: doctor123"
puts "  Name: Dr. Priya Sharma"
puts ""
puts "Doctor 3 (Dermatologist - Mumbai):"
puts "  Phone: +919876543212"
puts "  Password: doctor123"
puts "  Name: Dr. Anita Desai"
puts ""
puts "Patient 1 (Mumbai):"
puts "  Phone: +919123456789"
puts "  Password: patient123"
puts "  Name: Amit Patel"
puts ""
puts "Patient 2 (Delhi):"
puts "  Phone: +919123456788"
puts "  Password: patient123"
puts "  Name: Sneha Reddy"
puts ""
puts "Patient 3 (Mumbai):"
puts "  Phone: +919123456787"
puts "  Password: patient123"
puts "  Name: Rahul Verma"
puts ""
puts "Patient 4-10 (Delhi):"
puts "  Phone: +919123456786 to +919123456780"
puts "  Password: patient123"
puts "  Names: Priya Mehta, Vikram Singh, Anjali Kapoor,"
puts "         Rohan Malhotra, Kavita Joshi, Arjun Nair, Neha Gupta"
puts ""

# ===== LAB ACCOUNTS =====
puts "\nCreating lab accounts..."

vijay_lab = User.create!(
  full_name: "Vijay Labs",
  phone_number: "+919111111111",
  email: "contact@vijaylabs.com",
  password: "lab123456",
  password_confirmation: "lab123456",
  role: :lab,
  organization_name: "Vijay Diagnostic Labs Private Limited",
  lab_license_number: "LAB-MH-2018-12345",
  lab_type: "Diagnostic",
  location_city: "Mumbai",
  location_pin_code: "400001",
  address: "123 MG Road, Fort, Mumbai - 400001",
  latitude: 18.9338,
  longitude: 72.8350,
  is_verified: true,
  phone_verified_at: Time.current
)

apollo_lab = User.create!(
  full_name: "Apollo Diagnostics",
  phone_number: "+919222222222",
  email: "info@apollodiagnostics.com",
  password: "lab123456",
  password_confirmation: "lab123456",
  role: :lab,
  organization_name: "Apollo Diagnostics Limited",
  lab_license_number: "LAB-MH-2015-67890",
  lab_type: "Pathology",
  location_city: "Mumbai",
  location_pin_code: "400028",
  address: "456 Linking Road, Bandra West, Mumbai - 400028",
  latitude: 19.0625,
  longitude: 72.8291,
  is_verified: true,
  phone_verified_at: Time.current
)

puts "✓ Created 2 lab accounts: Vijay Labs (+919111111111), Apollo (+919222222222) / lab123456"

# ===== COMPREHENSIVE PATIENT =====
puts "\nCreating comprehensive patient with full medical history..."

complete_patient = User.create!(
  full_name: "Rahul Sharma",
  phone_number: "+919333333333",
  email: "rahul.sharma@example.com",
  password: "patient123",
  password_confirmation: "patient123",
  role: :patient,
  location_city: "Mumbai",
  location_pin_code: "400002",
  address: "789 Juhu Tara Road, Mumbai - 400002",
  latitude: 19.1075,
  longitude: 72.8263,
  is_verified: true,
  phone_verified_at: Time.current,
  aadhar_number: "123456789012",
  gender: "Male",
  date_of_birth: Date.new(1985, 3, 15),
  physical_activity_level: "Moderately Active",
  family_physician: "Dr. Rajesh Kumar",
  race: "Asian",
  height_cm: 175.0,
  weight_kg: 78.5,
  blood_group: "B+",
  emergency_contact_name: "Priya Sharma",
  emergency_contact_phone: "+919444444444",
  profile_completed: true
)

# Medical Conditions
PatientMedicalCondition.create!([
  {patient: complete_patient, condition_name: "Type 2 Diabetes", diagnosed_date: Date.new(2018, 6, 10), is_ongoing: true, notes: "Moderate severity. HbA1c stable at 6.8%"},
  {patient: complete_patient, condition_name: "Hypertension", diagnosed_date: Date.new(2019, 2, 5), is_ongoing: true, notes: "Mild severity. BP 130/85"},
  {patient: complete_patient, condition_name: "Hyperlipidemia", diagnosed_date: Date.new(2020, 8, 20), is_ongoing: true, notes: "Mild severity. On statin therapy"}
])

# Medications
PatientMedication.create!([
  {patient: complete_patient, medication_name: "Metformin", dosage: "500mg", frequency: "Twice daily", prescribed_date: Date.new(2018, 6, 15), prescribed_by: "Dr. Rajesh Kumar", is_current: true},
  {patient: complete_patient, medication_name: "Amlodipine", dosage: "5mg", frequency: "Once daily", prescribed_date: Date.new(2019, 2, 10), prescribed_by: "Dr. Rajesh Kumar", is_current: true},
  {patient: complete_patient, medication_name: "Atorvastatin", dosage: "10mg", frequency: "Once daily", prescribed_date: Date.new(2020, 8, 25), prescribed_by: "Dr. Rajesh Kumar", is_current: true},
  {patient: complete_patient, medication_name: "Aspirin", dosage: "75mg", frequency: "Once daily", prescribed_date: Date.new(2019, 3, 1), prescribed_by: "Dr. Rajesh Kumar", is_current: true},
  {patient: complete_patient, medication_name: "Vitamin D3", dosage: "60000 IU", frequency: "Weekly", prescribed_date: Date.new(2021, 1, 10), prescribed_by: "Dr. Rajesh Kumar", is_current: true}
])

# Allergies
PatientAllergy.create!([
  {patient: complete_patient, allergen_name: "Penicillin", severity: "Severe", reaction: "Rash, breathing difficulty", diagnosed_date: Date.new(2010, 7, 5), notes: "Anaphylactic reaction 2010"},
  {patient: complete_patient, allergen_name: "Peanuts", severity: "Moderate", reaction: "Hives, lip swelling", diagnosed_date: Date.new(2005, 3, 20), notes: "Carry antihistamines"}
])

# Surgeries
PatientSurgery.create!([
  {patient: complete_patient, surgery_name: "Appendectomy", surgery_date: Date.new(2015, 9, 12), hospital_name: "Lilavati Hospital", surgeon_name: "Dr. Anil Mehta"},
  {patient: complete_patient, surgery_name: "Hernia Repair", surgery_date: Date.new(2022, 4, 18), hospital_name: "Breach Candy Hospital", surgeon_name: "Dr. Suresh Patel"}
])

# Lab Reports
PatientMedicalReport.create!([
  {patient: complete_patient, uploaded_by_lab: vijay_lab, uploaded_by: "Vijay Labs", report_type: "HbA1c (Diabetes)", report_date: 15.days.ago, ai_summary: "HbA1c: 6.8% (Target <7%). Well controlled."},
  {patient: complete_patient, uploaded_by_lab: vijay_lab, uploaded_by: "Vijay Labs", report_type: "Lipid Profile", report_date: 20.days.ago, ai_summary: "Total Cholesterol: 195. LDL: 115 (slightly high)."},
  {patient: complete_patient, uploaded_by_lab: apollo_lab, uploaded_by: "Apollo Diagnostics", report_type: "Complete Blood Count (CBC)", report_date: 30.days.ago, ai_summary: "All normal. Hb: 14.2 g/dL."},
  {patient: complete_patient, uploaded_by_lab: apollo_lab, uploaded_by: "Apollo Diagnostics", report_type: "Kidney Function Test (KFT)", report_date: 30.days.ago, ai_summary: "eGFR: 92. Normal kidney function."},
  {patient: complete_patient, uploaded_by_lab: vijay_lab, uploaded_by: "Vijay Labs", report_type: "Liver Function Test (LFT)", report_date: 30.days.ago, ai_summary: "Liver enzymes normal. Safe for statin."}
])

puts "✓ Rahul Sharma (+919333333333 / patient123) - Age #{complete_patient.age}, BMI #{complete_patient.bmi}"
puts "  3 conditions, 5 meds, 2 allergies, 2 surgeries, 5 lab reports with AI summaries"

puts "-"*60
puts "Statistics:"
puts "  Total Users: #{User.count}"
puts "  Labs: #{User.lab.count}"
puts "  Doctors: #{User.doctor.count} (#{User.where(role: :doctor, is_verified: true).count} verified)"
puts "  Patients: #{User.patient.count}"
puts "  Admins: #{User.admin.count}"
puts "  Medical Conditions: #{PatientMedicalCondition.count}"
puts "  Medications: #{PatientMedication.count}"
puts "  Allergies: #{PatientAllergy.count}"
puts "  Surgeries: #{PatientSurgery.count}"
puts "  Medical Reports: #{PatientMedicalReport.count}"
puts "  Appointment Slots: #{AppointmentSlot.count}"
puts "  Appointments: #{Appointment.count}"
puts "  Symptom Reports: #{SymptomReport.count}"
puts "  Test Orders: #{TestOrder.count}"
puts "  Reviews: #{Review.count}"
puts "  Messages: #{Message.count}"
puts "  Notifications: #{Notification.count}"
puts "  Awards: #{Award.count}"
puts "  Unavailable Dates: #{UnavailableDate.count}"
puts "  Audit Logs: #{AuditLog.count}"
puts "="*60

# ===== ORGANIZATIONS =====
puts "\nCreating organizations..."

# Create Apollo Hospitals Organization
apollo_org_user = User.create!(
  full_name: "Apollo Hospitals",
  email: "admin@apollohospitals.com",
  phone_number: "+912233445566",
  password: "org123456",
  password_confirmation: "org123456",
  role: :organization,
  location_city: "Mumbai",
  location_pin_code: "400001",
  is_verified: true,
  phone_verified_at: Time.current
)

apollo_org = Organization.create!(
  user: apollo_org_user,
  tin_number: "TIN27AABCA1234F1Z5",
  organization_name: "Apollo Hospitals Mumbai",
  organization_type: "Multi-Specialty Hospital",
  address: "Apollo Hospital, Greams Lane",
  city: "Mumbai",
  state: "Maharashtra",
  pincode: "400001",
  contact_email: "admin@apollohospitals.com",
  contact_phone: "+912233445566",
  registration_number: "REG-MH-2010-001",
  description: "Leading multi-specialty hospital chain providing world-class healthcare"
)

# Create Lilavati Hospital Organization
lilavati_org_user = User.create!(
  full_name: "Lilavati Hospital",
  email: "admin@lilavatihospital.com",
  phone_number: "+912266886688",
  password: "org123456",
  password_confirmation: "org123456",
  role: :organization,
  location_city: "Mumbai",
  location_pin_code: "400050",
  is_verified: true,
  phone_verified_at: Time.current
)

lilavati_org = Organization.create!(
  user: lilavati_org_user,
  tin_number: "TIN27BBBCA5678F1Z9",
  organization_name: "Lilavati Hospital & Research Centre",
  organization_type: "Multi-Specialty Hospital",
  address: "A-791, Bandra Reclamation, Bandra West",
  city: "Mumbai",
  state: "Maharashtra",
  pincode: "400050",
  contact_email: "admin@lilavatihospital.com",
  contact_phone: "+912266886688",
  registration_number: "REG-MH-2008-002",
  description: "Tertiary care multi-specialty hospital with state-of-the-art facilities"
)

puts "✓ Created 2 organizations: Apollo Hospitals, Lilavati Hospital"

# ===== LAB PROFILES =====
puts "\nCreating lab profiles for existing lab users..."

if vijay_lab && !vijay_lab.lab_profile
  Lab.create!(
    user: vijay_lab,
    tin_number: "TIN27VIJLA9876F1Z2",
    lab_name: "Vijay Diagnostic Labs Private Limited",
    lab_license_number: "LAB-MH-2018-12345",
    lab_type: "Diagnostic",
    address: "123 MG Road, Fort, Mumbai - 400001",
    city: "Mumbai",
    state: "Maharashtra",
    pincode: "400001",
    contact_email: "contact@vijaylabs.com",
    contact_phone: "+919111111111",
    services_offered: "Blood Tests, X-Ray, ECG, Ultrasound, CT Scan",
    organization: apollo_org
  )
end

if apollo_lab && !apollo_lab.lab_profile
  Lab.create!(
    user: apollo_lab,
    tin_number: "TIN27APODIA1122F1Z3",
    lab_name: "Apollo Diagnostics Limited",
    lab_license_number: "LAB-MH-2015-67890",
    lab_type: "Pathology",
    address: "456 Linking Road, Bandra West, Mumbai - 400028",
    city: "Mumbai",
    state: "Maharashtra",
    pincode: "400028",
    contact_email: "info@apollodiagnostics.com",
    contact_phone: "+919222222222",
    services_offered: "Pathology, Biochemistry, Microbiology, Molecular Diagnostics",
    organization: apollo_org
  )
end

puts "✓ Created lab profiles for Vijay Labs and Apollo Diagnostics"

# ===== PHARMACIES =====
puts "\nCreating pharmacies..."

medplus_user = User.create!(
  full_name: "MedPlus Pharmacy",
  email: "contact@medplus.in",
  phone_number: "+919888888888",
  password: "pharmacy123",
  password_confirmation: "pharmacy123",
  role: :pharmacy,
  location_city: "Mumbai",
  location_pin_code: "400050",
  is_verified: true,
  phone_verified_at: Time.current
)

medplus_pharmacy = Pharmacy.create!(
  user: medplus_user,
  tin_number: "TIN27MEDPL7890F1Z6",
  pharmacy_name: "MedPlus Pharmacy - Bandra",
  pharmacy_license_number: "PHAR-MH-2015-1001",
  address: "Shop 5, Bandra Link Road, Bandra West",
  city: "Mumbai",
  state: "Maharashtra",
  pincode: "400050",
  contact_email: "contact@medplus.in",
  contact_phone: "+919888888888",
  delivery_fee: 50.0,
  home_delivery_available: true,
  operating_hours: "Mon-Sat: 8AM-10PM, Sun: 9AM-9PM"
)

apollo_pharmacy_user = User.create!(
  full_name: "Apollo Pharmacy",
  email: "info@apollopharmacy.in",
  phone_number: "+919777777777",
  password: "pharmacy123",
  password_confirmation: "pharmacy123",
  role: :pharmacy,
  location_city: "Mumbai",
  location_pin_code: "400001",
  is_verified: true,
  phone_verified_at: Time.current
)

apollo_pharmacy = Pharmacy.create!(
  user: apollo_pharmacy_user,
  tin_number: "TIN27APOPH4560F1Z7",
  pharmacy_name: "Apollo Pharmacy - Fort",
  pharmacy_license_number: "PHAR-MH-2012-1002",
  address: "Ground Floor, Apollo Building, Fort",
  city: "Mumbai",
  state: "Maharashtra",
  pincode: "400001",
  contact_email: "info@apollopharmacy.in",
  contact_phone: "+919777777777",
  delivery_fee: 40.0,
  home_delivery_available: true,
  operating_hours: "Mon-Sun: 24 Hours"
)

puts "✓ Created 2 pharmacies: MedPlus (+919888888888), Apollo Pharmacy (+919777777777) / pharmacy123"

# ===== LINK DOCTORS TO ORGANIZATIONS =====
puts "\nLinking doctors to organizations..."

if doctor1 && doctor1.doctor_profile
  DoctorOrganization.create!(
    doctor: doctor1.doctor_profile,
    organization: apollo_org,
    department: "Cardiology",
    designation: "Senior Consultant",
    joined_date: Date.new(2015, 6, 1),
    active: true
  )

  DoctorOrganization.create!(
    doctor: doctor1.doctor_profile,
    organization: lilavati_org,
    department: "Cardiology",
    designation: "Visiting Consultant",
    joined_date: Date.new(2018, 3, 15),
    active: true
  )
end

if doctor2 && doctor2.doctor_profile
  DoctorOrganization.create!(
    doctor: doctor2.doctor_profile,
    organization: apollo_org,
    department: "ENT",
    designation: "Consultant",
    joined_date: Date.new(2017, 4, 1),
    active: true
  )
end

if doctor3 && doctor3.doctor_profile
  DoctorOrganization.create!(
    doctor: doctor3.doctor_profile,
    organization: lilavati_org,
    department: "Dermatology",
    designation: "Senior Consultant",
    joined_date: Date.new(2016, 8, 10),
    active: true
  )
end

puts "✓ Linked doctors to organizations"

# ===== PATIENT PROFILE FOR COMPREHENSIVE PATIENT =====
if complete_patient && !complete_patient.patient_profile
  Patient.create!(
    user: complete_patient,
    aadhar_number: complete_patient.aadhar_number || "123456789012",
    full_name: complete_patient.full_name,
    gender: complete_patient.gender,
    date_of_birth: complete_patient.date_of_birth,
    phone_number: complete_patient.phone_number,
    blood_group: complete_patient.blood_group,
    height_cm: complete_patient.height_cm,
    weight_kg: complete_patient.weight_kg,
    physical_activity_level: complete_patient.physical_activity_level,
    race: complete_patient.race,
    family_physician: complete_patient.family_physician,
    emergency_contact_name: complete_patient.emergency_contact_name,
    emergency_contact_phone: complete_patient.emergency_contact_phone,
    profile_completed: complete_patient.profile_completed
  )
  puts "✓ Created patient profile for Rahul Sharma"
end

puts "="*60
puts "Extended Statistics:"
puts "  Organizations: #{Organization.count}"
puts "  Lab Profiles: #{Lab.count}"
puts "  Pharmacy Profiles: #{Pharmacy.count}"
puts "  Patient Profiles: #{Patient.count}"
puts "  Doctor Profiles: #{Doctor.count}"
puts "  Doctor-Organization Links: #{DoctorOrganization.count}"
puts "="*60
puts "\n✓ Seed data created successfully!"
puts "\nAll database tables now have seed data!"
