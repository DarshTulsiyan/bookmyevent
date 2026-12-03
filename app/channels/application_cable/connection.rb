module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      if (id = cookies.encrypted[:session_token] || session_id_from_cookie)
        User.find_by(id: id)
      end
    end

    def session_id_from_cookie
      # Rails session stores user_id — read it from the signed cookie
      env["rack.session"]&.dig("user_id")
    end
  end
end
