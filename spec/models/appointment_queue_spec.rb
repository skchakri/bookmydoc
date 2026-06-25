require 'rails_helper'

RSpec.describe Appointment, type: :model do
  describe '#queue_info' do
    let(:doctor) { create(:user, :doctor) }
    let(:day) { Time.current.beginning_of_day }

    def book(start_hour, **attrs)
      create(:appointment,
             doctor: doctor,
             scheduled_start: day + start_hour.hours,
             scheduled_end: day + start_hour.hours + 15.minutes,
             **attrs)
    end

    it 'returns 1-based position ordered by scheduled time' do
      first = book(9)
      second = book(10)
      third = book(11)

      expect(first.queue_info[:number]).to eq(1)
      expect(second.queue_info[:number]).to eq(2)
      expect(third.queue_info[:number]).to eq(3)
      expect(third.queue_info[:total]).to eq(3)
    end

    it 'counts only patients ahead, never exposing their details' do
      book(9)
      book(10)
      mine = book(11)

      info = mine.queue_info
      expect(info[:ahead]).to eq(2)
      expect(info.keys).to match_array(%i[number total ahead doctor_busy])
    end

    it 'excludes completed appointments from the ahead count but keeps queue number stable' do
      done = book(9)
      done.update!(status: :completed)
      mine = book(10)

      expect(mine.queue_info[:number]).to eq(2)
      expect(mine.queue_info[:ahead]).to eq(0)
    end

    it 'ignores cancelled and pending-payment appointments entirely' do
      book(9, status: :cancelled, payment_status: :unpaid)
      book(10, status: :pending_payment, payment_status: :unpaid)
      mine = book(11)

      expect(mine.queue_info[:number]).to eq(1)
      expect(mine.queue_info[:ahead]).to eq(0)
    end

    it 'respects the doctor drag-reorder position over scheduled time' do
      late = book(11)
      early = book(9)
      late.update!(position: 0)
      early.update!(position: 1)

      expect(late.queue_info[:number]).to eq(1)
      expect(early.queue_info[:number]).to eq(2)
      expect(early.queue_info[:ahead]).to eq(1)
    end

    it 'includes appointments moved by the doctor' do
      moved = book(9)
      moved.update!(status: :moved_by_doctor)
      mine = book(10)

      expect(mine.queue_info[:ahead]).to eq(1)
      expect(moved.queue_info[:number]).to eq(1)
    end

    it 'returns nil for appointments without a queue place' do
      pending = book(9, status: :pending_payment, payment_status: :unpaid)
      cancelled = book(10, status: :cancelled)

      expect(pending.queue_info).to be_nil
      expect(cancelled.queue_info).to be_nil
    end

    it 'only considers the same doctor and the same day' do
      other_doctor = create(:user, :doctor)
      create(:appointment, doctor: other_doctor,
                           scheduled_start: day + 9.hours, scheduled_end: day + 9.hours + 15.minutes)
      book(9 + 24) # tomorrow
      mine = book(10)

      expect(mine.queue_info[:number]).to eq(1)
      expect(mine.queue_info[:ahead]).to eq(0)
    end
  end
end
