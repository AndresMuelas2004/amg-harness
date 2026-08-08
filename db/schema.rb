# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_07_13_150001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "chats", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "generated_on", null: false
    t.bigint "model_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["model_id"], name: "index_chats_on_model_id"
    t.index ["user_id", "generated_on"], name: "index_chats_on_user_id_and_generated_on", unique: true
    t.index ["user_id"], name: "index_chats_on_user_id"
  end

  create_table "dietary_profiles", force: :cascade do |t|
    t.string "allergens", default: [], array: true
    t.text "allergens_other"
    t.datetime "created_at", null: false
    t.text "health_notes"
    t.text "taste_notes"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_dietary_profiles_on_user_id", unique: true
  end

  create_table "foods", force: :cascade do |t|
    t.string "brand"
    t.decimal "calories", precision: 7, scale: 2
    t.decimal "carbs_g", precision: 7, scale: 2
    t.datetime "created_at", null: false
    t.text "description"
    t.decimal "fat_g", precision: 7, scale: 2
    t.decimal "fiber_g", precision: 7, scale: 2
    t.string "name", null: false
    t.decimal "protein_g", precision: 7, scale: 2
    t.decimal "salt_g", precision: 7, scale: 2
    t.decimal "saturated_fat_g", precision: 7, scale: 2
    t.string "serving_kind"
    t.decimal "sugars_g", precision: 7, scale: 2
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_foods_on_user_id"
  end

  create_table "identities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["provider", "uid"], name: "index_identities_on_provider_and_uid", unique: true
    t.index ["user_id"], name: "index_identities_on_user_id"
  end

  create_table "meal_entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "eaten_at", null: false
    t.string "meal_type"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id", "eaten_at"], name: "index_meal_entries_on_user_id_and_eaten_at"
    t.index ["user_id"], name: "index_meal_entries_on_user_id"
  end

  create_table "meal_items", force: :cascade do |t|
    t.decimal "calories", precision: 7, scale: 2
    t.decimal "carbs_g", precision: 7, scale: 2
    t.datetime "created_at", null: false
    t.decimal "fat_g", precision: 7, scale: 2
    t.bigint "food_id"
    t.bigint "meal_entry_id", null: false
    t.string "name", null: false
    t.decimal "protein_g", precision: 7, scale: 2
    t.decimal "quantity", precision: 8, scale: 2
    t.integer "text_length"
    t.integer "text_start"
    t.string "unit"
    t.datetime "updated_at", null: false
    t.index ["food_id"], name: "index_meal_items_on_food_id"
    t.index ["meal_entry_id"], name: "index_meal_items_on_meal_entry_id"
  end

  create_table "messages", force: :cascade do |t|
    t.integer "cache_creation_tokens"
    t.integer "cached_tokens"
    t.bigint "chat_id", null: false
    t.text "content"
    t.json "content_raw"
    t.datetime "created_at", null: false
    t.integer "input_tokens"
    t.bigint "model_id"
    t.integer "output_tokens"
    t.string "role", null: false
    t.text "thinking_signature"
    t.text "thinking_text"
    t.integer "thinking_tokens"
    t.bigint "tool_call_id"
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_messages_on_chat_id"
    t.index ["model_id"], name: "index_messages_on_model_id"
    t.index ["role"], name: "index_messages_on_role"
    t.index ["tool_call_id"], name: "index_messages_on_tool_call_id"
  end

  create_table "models", force: :cascade do |t|
    t.jsonb "capabilities", default: []
    t.integer "context_window"
    t.datetime "created_at", null: false
    t.string "family"
    t.date "knowledge_cutoff"
    t.integer "max_output_tokens"
    t.jsonb "metadata", default: {}
    t.jsonb "modalities", default: {}
    t.datetime "model_created_at"
    t.string "model_id", null: false
    t.string "name", null: false
    t.jsonb "pricing", default: {}
    t.string "provider", null: false
    t.datetime "updated_at", null: false
    t.index ["capabilities"], name: "index_models_on_capabilities", using: :gin
    t.index ["family"], name: "index_models_on_family"
    t.index ["modalities"], name: "index_models_on_modalities", using: :gin
    t.index ["provider", "model_id"], name: "index_models_on_provider_and_model_id", unique: true
    t.index ["provider"], name: "index_models_on_provider"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "tool_calls", force: :cascade do |t|
    t.jsonb "arguments", default: {}
    t.datetime "created_at", null: false
    t.bigint "message_id", null: false
    t.string "name", null: false
    t.text "thought_signature"
    t.string "tool_call_id", null: false
    t.datetime "updated_at", null: false
    t.index ["message_id"], name: "index_tool_calls_on_message_id"
    t.index ["name"], name: "index_tool_calls_on_name"
    t.index ["tool_call_id"], name: "index_tool_calls_on_tool_call_id", unique: true
  end

  create_table "training_blocks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "days", default: [], array: true
    t.text "description"
    t.string "frequency"
    t.string "name"
    t.string "schedule"
    t.bigint "training_profile_id", null: false
    t.datetime "updated_at", null: false
    t.index ["training_profile_id"], name: "index_training_blocks_on_training_profile_id"
  end

  create_table "training_profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "notes"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_training_profiles_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.string "email_address", null: false
    t.string "goal"
    t.integer "height_cm"
    t.string "language", default: "es", null: false
    t.string "name"
    t.string "password_digest"
    t.string "sex"
    t.datetime "updated_at", null: false
    t.decimal "weight_kg", precision: 5, scale: 2
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chats", "models"
  add_foreign_key "chats", "users"
  add_foreign_key "dietary_profiles", "users"
  add_foreign_key "foods", "users"
  add_foreign_key "identities", "users"
  add_foreign_key "meal_entries", "users"
  add_foreign_key "meal_items", "foods"
  add_foreign_key "meal_items", "meal_entries"
  add_foreign_key "messages", "chats"
  add_foreign_key "messages", "models"
  add_foreign_key "messages", "tool_calls"
  add_foreign_key "sessions", "users"
  add_foreign_key "tool_calls", "messages"
  add_foreign_key "training_blocks", "training_profiles"
  add_foreign_key "training_profiles", "users"
end
