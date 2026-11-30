# Lists the devices (sessions) the current user is logged in on and lets them
# log out of any of them.
class DevicesController < ApplicationController
  def index
    @sessions = Current.user.sessions.active.order(updated_at: :desc)
  end

  def destroy
    target = Current.user.sessions.find(params[:id])

    if target == Current.session
      terminate_session
      redirect_to new_session_path, status: :see_other, notice: "ログアウトしました。"
    else
      target.destroy
      redirect_to devices_path, status: :see_other, notice: "その端末をログアウトさせました。"
    end
  end

  def destroy_others
    Current.user.sessions.where.not(id: Current.session.id).destroy_all
    redirect_to devices_path, status: :see_other, notice: "他のすべての端末をログアウトさせました。"
  end
end
