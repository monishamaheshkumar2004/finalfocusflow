defmodule FocusFlowWeb.TasksLive do
  use FocusFlowWeb, :live_view

  alias FocusFlow.Tasks.Task

  @impl true
  def mount(_params, session, socket) do
    # 🔹 Always get current_user from session
    current_user = session["current_user"]

    socket =
      socket
      |> assign(:current_user, current_user)
      |> assign(:tasks, [])
      |> assign(:new_title, "")
      |> assign(:new_priority, "medium")
      |> assign(:new_lat, "")
      |> assign(:new_lng, "")
      |> assign(:filter, "all")

    # 🔐 Redirect if not logged in
    if is_nil(current_user) do
      {:ok, redirect(socket, to: "/sign-in")}
    else
      # 🔔 Subscribe to PubSub only when LiveView is connected
      if connected?(socket) do
        user_id = current_user.id

        FocusFlowWeb.Endpoint.subscribe("tasks:created:#{user_id}")
        FocusFlowWeb.Endpoint.subscribe("tasks:updated:#{user_id}")
        FocusFlowWeb.Endpoint.subscribe("tasks:destroyed:#{user_id}")
      end

      # 📥 Load user-specific tasks
      tasks = fetch_tasks(current_user)
      {:ok, assign(socket, :tasks, tasks)}
    end
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, assign(socket, :filter, params["filter"] || "all")}
  end

  # 🔹 Fetch tasks using Ash with actor
  defp fetch_tasks(user) do
    case Ash.read(Task, actor: user) do
      {:ok, tasks} -> tasks
      {:error, _} -> []
    end
  end

  @impl true
  def handle_event("filter", %{"filter" => filter}, socket) do
    {:noreply, assign(socket, :filter, filter)}
  end

  @impl true
  def handle_event("validate", params, socket) do
    {:noreply,
     socket
     |> assign(:new_title, params["title"] || "")
     |> assign(:new_priority, params["priority"] || "medium")
     |> assign(:new_lat, params["lat"] || "")
     |> assign(:new_lng, params["lng"] || "")}
  end

  @impl true
  def handle_event("create_task", params, socket) do
    user = socket.assigns.current_user

    attrs = %{
      title: params["title"],
      priority: params["priority"] || "medium",
      location:
        if(params["lat"] != "" or params["lng"] != "") do
          %{"lat" => params["lat"], "lng" => params["lng"]}
        else
          nil
        end
    }

    case Ash.create(Task, attrs, actor: user) do
      {:ok, _task} ->
        {:noreply,
         socket
         |> assign(:new_title, "")
         |> assign(:new_lat, "")
         |> assign(:new_lng, "")
         |> put_flash(:info, "Task created successfully!")}

      {:error, error} ->
        IO.inspect(error, label: "TASK_CREATE_ERROR")
        {:noreply, put_flash(socket, :error, "Could not create task")}
    end
  end

  @impl true
  def handle_event("toggle_complete", %{"id" => id}, socket) do
    user = socket.assigns.current_user
    task = Enum.find(socket.assigns.tasks, &(&1.id == id))

    if task do
      case Ash.update(task, %{completed: !task.completed}, actor: user) do
        {:ok, _} -> {:noreply, socket}
        {:error, _} -> {:noreply, put_flash(socket, :error, "Update failed")}
      end
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_event("delete_task", %{"id" => id}, socket) do
    user = socket.assigns.current_user
    task = Enum.find(socket.assigns.tasks, &(&1.id == id))

    if task do
      case Ash.destroy(task, actor: user) do
        :ok -> {:noreply, socket}
        {:error, _} -> {:noreply, put_flash(socket, :error, "Delete failed")}
      end
    else
      {:noreply, socket}
    end
  end

  # 🔔 PubSub real-time updates
  @impl true
  def handle_info(%{event: event}, socket)
      when event in ["created", "updated", "destroyed"] do
    {:noreply, assign(socket, :tasks, fetch_tasks(socket.assigns.current_user))}
  end
end
