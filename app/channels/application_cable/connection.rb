module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    # Reuse the same cookie-based session the web app uses (key set in
    # config/application.rb) so WebSocket connections are authenticated as the
    # logged-in user without a separate token scheme.
    def find_verified_user
      user_id = session_user_id
      user = User.find_by(id: user_id) if user_id
      user || reject_unauthorized_connection
    end

    def session_user_id
      session = cookies.encrypted['_bookmydoc_session']
      return nil unless session

      session['user_id'] || session[:user_id]
    end
  end
end
