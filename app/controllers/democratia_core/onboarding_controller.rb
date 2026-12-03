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
        onboarding_step: current_user.custom_fields[
          "democratia_onboarding_step"
        ].to_i,
      }
    end

    def complete
      current_user.with_lock do
        step = current_user.custom_fields[
          "democratia_onboarding_step"
        ].to_i

        if step != 4
          return render json: { error: "Onboarding incomplete" }, status: 422
        end

        current_user.custom_fields["democratia_onboarding_completed"] = true
        current_user.save_custom_fields
      end

      render json: { onboarding_completed: true }
    end

    def update
      step = Integer(params[:step].to_s, exception: false)

      current_user.with_lock do
        current_step = current_user.custom_fields[
          "democratia_onboarding_step"
        ].to_i

        if step.nil? || step.negative? || step > 4 || step > current_step + 1 || step < current_step
          return render json: { error: "Invalid step" }, status: 422
        end

        current_user.custom_fields["democratia_onboarding_step"] = step
        current_user.save_custom_fields
      end

      render json: { onboarding_step: step }
    end
  end
end
