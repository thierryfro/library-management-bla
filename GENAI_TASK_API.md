# Senior Rails Engineer – Generative AI Exercise

Below is the complete answer I would submit for this exercise, including:

1. the final prompt I would use with a GenAI coding tool  
2. the reasoning behind the prompt  
3. how I would validate the AI-generated code  
4. how I would explain my approach in an interview  

---

## 1) Prompt I would use

Generate a production-style Rails 7 API-only implementation for a Task resource, as if the code will be reviewed by senior Rails engineers.

### Context:
- This is a senior-level Rails exercise.
- Assume a basic User model already exists.
- The goal is not just scaffolding, but clean, idiomatic, maintainable Rails code.

### Functional requirements:
- Build a RESTful JSON API for Task with actions: index, show, create, update, destroy.
- Each Task belongs_to :user.
- Task attributes:
  - title:string
  - description:text
  - status:string
  - due_date:date

### Business rules:
- title is required
- status is required and must be one of: pending, in_progress, completed
- due_date is optional, but if present it cannot be in the past
- users can only access and manage their own tasks

### Technical requirements:
- Use idiomatic Rails conventions
- Prefer explicit and simple code over clever abstractions
- Do not use lifecycle callbacks such as before_save, after_save, after_commit, etc. unless absolutely necessary
- Keep business rules visible and easy to reason about
- Use model validations for straightforward data rules
- Add database constraints where appropriate for data integrity
- Scope all reads and writes through current_user.tasks
- Use strong parameters
- Return JSON responses with appropriate HTTP status codes
- Implement consistent error handling for:
  - unauthenticated requests
  - record not found
  - validation failures
  - malformed or invalid input
- Keep controllers lean, but do not introduce unnecessary service objects for simple CRUD
- Do not overengineer serialization; render plain JSON unless a serializer is clearly justified
- Add request specs for happy paths and important failure cases

### Authentication and authorization:
- Assume a minimal current_user helper for authentication in ApplicationController
- Show a simple token-based or header-based approach suitable for an API exercise
- Enforce authorization by scoping records through current_user

### Design preferences:
- Prefer storing status as a string with inclusion validation and a database check constraint
- Avoid hidden side effects and implicit behavior
- Favor clarity, maintainability, and Rails conventions

### Output format:
1. assumptions  
2. migration  
3. model  
4. application controller auth/error handling  
5. tasks controller  
6. routes  
7. request specs  
8. brief explanation of design choices and trade-offs  

---

## 2) Why I wrote the prompt this way

I designed this prompt to optimize for senior-level Rails judgment rather than raw code generation.

The main goal was not simply to generate working CRUD code, but to steer the AI toward code that would feel credible in a real Rails code review.

I made the prompt strong in a few specific ways:

- I framed the task as production-style Rails code, not a toy scaffold.  
  This pushes the model toward maintainability, readability, and realistic design choices.

- I explicitly constrained the AI away from common low-quality outputs.  
  AI tools often generate unnecessary lifecycle callbacks, extra service objects, hidden logic, or overengineered layers for simple CRUD. I wanted to avoid that.

- I made authorization a first-class concern.  
  In a real application, one of the most important risks is allowing users to access records they do not own. By forcing access through current_user.tasks, I guided the AI toward a safer implementation.

- I required both model-level validation and database-level integrity where appropriate.  
  That shows concern for both business rules and data correctness.

- I asked for request specs.  
  For an API, request specs are much more meaningful than superficial tests because they validate routing, authentication behavior, response shape, status codes, and failure scenarios.

- I emphasized explicitness and maintainability.  
  For a simple CRUD API, I think the best Rails solution is usually the most straightforward one. I intentionally avoided asking the AI for unnecessary abstractions.

In short, the prompt was designed not just to ask for code, but to constrain the design space. That is what makes AI-generated code more reliable in a senior engineering workflow.

---

## 3) Representative sample of the output code

Below is a representative sample of the type of code I would expect and keep after review.

### Migration

class CreateTasks < ActiveRecord::Migration[7.1]
  def change
    create_table :tasks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.string :status, null: false, default: "pending"
      t.date :due_date

      t.timestamps
    end

    add_index :tasks, [:user_id, :status]
    add_check_constraint :tasks,
                         "status IN ('pending', 'in_progress', 'completed')",
                         name: "tasks_status_check"
  end
end

### Model

class Task < ApplicationRecord
  STATUSES = %w[pending in_progress completed].freeze

  belongs_to :user

  validates :title, presence: true
  validates :status, presence: true, inclusion: { in: STATUSES }
  validate :due_date_not_in_past

  scope :recent_first, -> { order(created_at: :desc) }

  private

  def due_date_not_in_past
    return if due_date.blank?
    return unless due_date < Date.current

    errors.add(:due_date, "cannot be in the past")
  end
end

### ApplicationController

class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def current_user
    @current_user ||= User.find_by(id: request.headers["X-User-Id"])
  end

  def authenticate_user!
    return if current_user.present?

    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def render_not_found
    render json: { error: "Resource not found" }, status: :not_found
  end
end

### TasksController

class Api::V1::TasksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_task, only: %i[show update destroy]

  def index
    tasks = current_user.tasks.recent_first
    render json: tasks, status: :ok
  end

  def show
    render json: @task, status: :ok
  end

  def create
    task = current_user.tasks.new(task_params)

    if task.save
      render json: task, status: :created
    else
      render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @task.update(task_params)
      render json: @task, status: :ok
    else
      render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    head :no_content
  end

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :status, :due_date)
  end
end

### Routes

Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :tasks
    end
  end
end

### Request spec example

require "rails_helper"

RSpec.describe "/api/v1/tasks", type: :request do
  let(:user) { create(:user) }
  let(:headers) { { "X-User-Id" => user.id.to_s } }

  describe "POST /api/v1/tasks" do
    it "creates a task" do
      post "/api/v1/tasks",
           params: {
             task: {
               title: "Finish exercise",
               description: "Implement the task API",
               status: "pending",
               due_date: Date.current + 1.day
             }
           },
           headers: headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["title"]).to eq("Finish exercise")
    end

    it "returns 422 for invalid params" do
      post "/api/v1/tasks",
           params: {
             task: {
               title: "",
               status: "invalid_status"
             }
           },
           headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/tasks/:id" do
    it "does not allow access to another user's task" do
      other_user_task = create(:task, user: create(:user))

      get "/api/v1/tasks/#{other_user_task.id}", headers: headers

      expect(response).to have_http_status(:not_found)
    end
  end
end

---

## 4) How I validated the AI's suggestions

I treated the AI output as a first draft, not as final code.

My validation process focused on five areas:

1. Functional correctness  
2. Authorization and security  
3. Business rules and validations  
4. Idiomatic Rails quality  
5. Test coverage  

---

## 5) What I corrected or improved

- Authorization scope  
- Validation robustness  
- Database integrity  
- Error handling consistency  
- Test completeness  
- Overengineering  

---

## 6) How I handled edge cases

- 401 → unauthenticated  
- 404 → not found or not owned  
- 422 → validation errors  

---

## 7) Performance and idiomatic quality

- Queries scoped correctly  
- Indexes in place  
- No unnecessary complexity  

---

## 8) Interview explanation

I used AI as an accelerator, not a replacement for engineering judgment.

---

## 9) Short version

AI for speed, human for correctness.

---

## 10) Final statement

My prompt was designed not just to ask for code, but to constrain the design space.