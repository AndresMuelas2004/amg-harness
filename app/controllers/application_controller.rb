class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Signed-in pages render inside the navigation shell; auth screens opt out.
  layout "shell"

  around_action :switch_locale

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private
    # A user-supplied date (?date=YYYY-MM-DD), falling back to today.
    def parse_date(value)
      value.present? ? Date.parse(value.to_s) : Date.current
    rescue ArgumentError
      Date.current
    end

    # A user-supplied month (?month=YYYY-MM) as its first day, falling back to
    # the current month.
    def parse_month(value)
      Date.strptime(value.to_s, "%Y-%m").beginning_of_month
    rescue ArgumentError, TypeError
      Date.current.beginning_of_month
    end

    # The signed-in user's saved language wins; before login, the browser's
    # Accept-Language (es/en); otherwise the default (es).
    def switch_locale(&action)
      I18n.with_locale(locale_for_request, &action)
    end

    def locale_for_request
      Current.user&.language || locale_from_header || I18n.default_locale
    end

    def locale_from_header
      request.env["HTTP_ACCEPT_LANGUAGE"].to_s.scan(/[a-z]{2}/)
        .find { |code| I18n.available_locales.include?(code.to_sym) }
    end

    # Auth landing is "Create account" (views.md); native auth sends
    # unauthenticated visitors to sign-in, so override the destination.
    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to new_registration_path
    end
end
