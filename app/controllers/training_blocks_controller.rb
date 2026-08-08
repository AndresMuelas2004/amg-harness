class TrainingBlocksController < ApplicationController
  before_action :set_training_block, only: %i[ edit update destroy ]

  # Each block lives in its own turbo-frame on the training screen, so new/edit
  # serve just that frame's form and create/update/destroy stream the card back.
  # Progressive: with JS off every action falls back to a full page + redirect.
  def new
    @training_block = TrainingBlock.new
  end

  def create
    @training_block = training_profile.training_blocks.new(training_block_params)

    if @training_block.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to edit_training_profile_path, notice: t(".saved") }
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @training_block.update(training_block_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to edit_training_profile_path, notice: t(".saved") }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @training_block.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to edit_training_profile_path, notice: t(".removed") }
    end
  end

  private
    def set_training_block
      @training_block = Current.user.training_blocks.find(params[:id])
    end

    # The profile is the block's owner, so saving the first block is what creates
    # it. Built, not created: saving the block saves its new parent along with it,
    # so a rejected block leaves no empty profile behind (nor does merely opening
    # the training screen).
    def training_profile
      Current.user.training_profile || Current.user.build_training_profile
    end

    def training_block_params
      params.require(:training_block).permit(:name, :description, :schedule, :frequency, days: [])
    end
end
