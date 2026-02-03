defmodule FocusFlow.Api do
  use Ash.Domain

  authorization do
    authorize :by_default
  end

  resources do
    resource FocusFlow.Tasks.Task
    resource FocusFlow.Accounts.User
    resource FocusFlow.Accounts.Token
  end
end
