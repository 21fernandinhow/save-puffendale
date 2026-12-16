class TaskListsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_task_list, only: %i[ show update destroy ]
  before_action :require_ownership, only: %i[ show update destroy ]

  # GET /task_lists/1 or /task_lists/1.json
  def show
    @tasks = @task_list.tasks
  end

  # POST /task_lists or /task_lists.json
  def create
    @task_list = current_user.task_lists.new(task_list_params.except(:user_id))

    respond_to do |format|
      if @task_list.save
        format.html { redirect_to home_path, notice: "Lista de tarefas criada com sucesso!" }
        format.json { render :show, status: :created, location: @task_list }
      else
        format.html { redirect_to home_path, alert: "Erro ao criar lista de tarefas :/" }
        format.json { render json: @task_list.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /task_lists/1 or /task_lists/1.json
  def update
    respond_to do |format|
      if @task_list.update(task_list_params)
        format.html { redirect_to @task_list, notice: "Lista de tarefas atualizada =)", status: :see_other }
        format.json { render :show, status: :ok, location: @task_list }
      else
        format.html { redirect_to @task_list, alert: "O nome da lista não pode ficar em branco.", status: :see_other }
        format.json { render json: @task_list.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH /task_lists/reorder
  def reorder
    return head :bad_request unless params[:ids].is_a?(Array)

    params[:ids].each_with_index do |id, position|
      current_user.task_lists.where(id: id).update_all(position: position)
    end
    head :ok
  end

  # DELETE /task_lists/1 or /task_lists/1.json
  def destroy
    @task_list.destroy!

    respond_to do |format|
      format.html { redirect_to home_path, notice: "Lista de tarefas excluida com sucesso.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_task_list
      @task_list = TaskList.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def task_list_params
      params.require(:task_list).permit(:name)
    end

    # Only allow users to handle their own tasklists 
    def require_ownership
      redirect_to home_path, alert: "Acesso negado." unless @task_list.user == current_user
    end
end
