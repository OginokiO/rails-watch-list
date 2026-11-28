class Review < ApplicationRecord
  belongs_to :list

  # El contenido del review es obligatorio.
  validates :content, presence: true
end
