# Deletes sessions that have been idle longer than Session::EXPIRES_AFTER.
class PruneSessionsJob < ApplicationJob
  queue_as :default

  def perform
    Session.expired.delete_all
  end
end
