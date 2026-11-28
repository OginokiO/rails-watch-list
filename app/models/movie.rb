class Movie < ApplicationRecord
  # Una película tiene muchos bookmarks y muchas listas a través de bookmarks.
  # No se puede eliminar una película si está referenciada en al menos un bookmark
  # (la restricción está a nivel de base de datos con ON DELETE RESTRICT).
  has_many :bookmarks
  has_many :lists, through: :bookmarks

  # Validaciones: título único y overview obligatorio.
  validates :title, presence: true, uniqueness: true
  validates :overview, presence: true
end
