defmodule FocusFlow.TasksTest do
  use FocusFlow.DataCase

  alias FocusFlow.Tasks.Task
  alias FocusFlow.Api

  test "create task" do
    title = "Test Task"

    result =
      Task
      |> Ash.Changeset.for_create(:create, %{title: title})
      |> Ash.create()

    assert {:ok, %Task{title: ^title}} = result
  end

  test "list tasks" do
    assert {:ok, _} = FocusFlow.Api.read(Task)
  end

  test "update task" do
    title = "To update"

    task =
      Task
      |> Ash.Changeset.for_create(:create, %{title: title})
      |> Ash.create!()

    updated_task =
      task
      |> Ash.Changeset.for_update(:update, %{completed: true})
      |> Ash.update!()

    assert updated_task.completed == true
  end

  test "destroy task" do
    title = "To destroy"

    task =
      Task
      |> Ash.Changeset.for_create(:create, %{title: title})
      |> Ash.create!()

    Ash.destroy!(task)

    {:ok, tasks} = FocusFlow.Api.read(Task)
    assert Enum.find(tasks, &(&1.id == task.id)) == nil
  end
end
