class TheoryController < ApplicationController
  # The three approaches, read-only. `index` lists them (the current goal is
  # flagged in the view); `show` renders one approach's document for the current
  # locale. An unknown approach falls back to the index.
  def index
    @theories = Theory.all
  end

  def show
    @theory = Theory.find(params[:approach])
    redirect_to theory_path, alert: t(".not_found") unless @theory
  end
end
