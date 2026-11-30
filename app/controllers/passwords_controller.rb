class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[edit update]
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to new_password_path, alert: "試行回数が多すぎます。しばらくしてからもう一度お試しください。" }

  def new
  end

  def create
    if (user = User.find_by(email_address: params[:email_address].to_s.strip.downcase))
      PasswordsMailer.reset(user).deliver_later
    end

    # Same message whether or not the address exists (prevents user enumeration).
    redirect_to new_session_path, notice: "登録されているメールアドレスの場合、再設定用のメールを送信しました。"
  end

  def edit
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      @user.sessions.destroy_all   # a reset password logs out every device
      redirect_to new_session_path, notice: "パスワードを再設定しました。新しいパスワードでログインしてください。"
    else
      redirect_to edit_password_path(params[:token]),
                  alert: @user.errors.full_messages.to_sentence.presence || "パスワードが一致しません。"
    end
  end

  private

  def set_user_by_token
    @user = User.find_by_password_reset_token!(params[:token])
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    redirect_to new_password_path, alert: "再設定リンクが無効か、有効期限が切れています。"
  end
end
