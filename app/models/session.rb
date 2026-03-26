class Session < ApplicationRecord
  belongs_to :member, counter_cache: true
end
