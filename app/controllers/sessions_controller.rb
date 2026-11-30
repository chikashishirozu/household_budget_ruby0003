class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_session_path, alert: "試行回数が多すぎます。しばらくしてからもう一度お試しください。" }

  def new
  end

  def create
    # authenticate_by runs the password comparison in constant time even when the
    # user does not exist (protects against timing attacks / user enumeration).
    if (user = User.authenticate_by(params.permit(:email_address, :password)))
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "メールアドレスまたはパスワードが正しくありません。"
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other, notice: "ログアウトしました。"
  end
end
