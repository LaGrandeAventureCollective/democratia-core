# frozen_string_literal: true

module ::DemocratiaCore
  class OnboardingController < ::ApplicationController
    requires_login

    def page
      raise ::ApplicationController::RenderEmpty.new
    end

    def show
      render json: {
        onboarding_completed: current_user.custom_fields[
          "democratia_onboarding_completed"
        ] == true,
      }
    end
  end
end
