# frozen_string_literal: true

module Bpanel
  class NotesController < BaseController
    before_action :set_note, only: %i[show edit update destroy]
    before_action :verify_admin_presence, only: %i[destroy]

    def show; end

    def edit; end

    def update
      return render :edit unless @note.update(note_params)

      user = @note.notable_type == 'User' ? @note.notable : @note.notable.user
      redirect_to bpanel_user_path(user), notice: 'Note is successfully updated.'
    end

    def destroy
      return redirect_to bpanel_user_path(@notable), notice: 'Note is successfully destroyed.' if @note.destroy

      redirect_to bpanel_user_path(@notable), alert: 'Some problem occured, Could not destroy Note.'
    end

    private

    def set_notable
      @notable = @note.notable
    end

    def set_note
      @note = Note.find_by(id: params[:id])
      set_notable
    end

    def note_params
      params.require(:note).permit(:subject, :content).merge!(creator_id: true_user.id)
    end

    def verify_admin_presence
      return if true_user.administrative_right?

      redirect_to bpanel_user_path(@user), alert: 'You are not authorized to do this action.'
    end
  end
end
