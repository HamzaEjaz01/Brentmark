# frozen_string_literal: true

module VimeoMe2
  module Http
    class HttpRequest
      alias original_make_http_request make_http_request

      def make_http_request(method, end_point, allowed_status = 200)
        # Automatically allow 204 for delete requests
        allowed_status = [200, 204] if method.to_sym == :delete && allowed_status == 200

        original_make_http_request(method, end_point, allowed_status)
      end
    end
  end
end
