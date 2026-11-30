class Session < ApplicationRecord
  # A session that has not been used for this long is treated as logged out.
  EXPIRES_AFTER = 30.days

  belongs_to :user

  scope :active,  -> { where(updated_at: EXPIRES_AFTER.ago..) }
  scope :expired, -> { where(updated_at: ...EXPIRES_AFTER.ago) }
end
