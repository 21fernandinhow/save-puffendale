require "application_system_test_case"

class GameLoopTest < ApplicationSystemTestCase
  test "user logs in, creates a list, completes a task and earns points" do
    visit new_user_session_path
    fill_in "E-mail", with: "alice@example.com"
    fill_in "Senha", with: FIXTURE_PASSWORD
    click_on "Entrar"

    assert_text "Bem-vindo, Alice!"

    fill_in "Nome da lista", with: "Estudos"
    click_on "Criar"
    assert_text "Lista de tarefas criada com sucesso!"

    find(".card-title", text: "Estudos").click
    fill_in "Nova tarefa...", with: "Ler capítulo 1"
    click_on "Criar"
    assert_text "Task criada com sucesso!"

    find("input[type=checkbox]").check
    assert_text "Task atualizada com sucesso!"
    assert_selector ".badge", text: "10"
  end
end
