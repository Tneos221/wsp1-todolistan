
require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

   get '/' do
    redirect '/todos'
  end

  get '/todos' do
    db = SQLite3::Database.new("db/sqlite.db")
    db.results_as_hash = true
    @todos = db.execute("SELECT * FROM todos")
    
    ap @todos
    
    erb :"todos/index"
  end

  get '/todos/:id/edit' do |id|
    @todos = db.execute(
      'SELECT * FROM todos WHERE id = ?',
      id
    ).first

  
    erb(:"todos/edit")
  end


   post '/todos/:id/delete' do |id|
    db.execute('DELETE FROM todos WHERE id = ?', id)
    redirect('/todos')
  end

  post '/todos/:id' do |id|
    db.execute(
      'UPDATE todos
       SET name = ?, description = ?
       WHERE id = ?',
      [
        params[:name],
        params[:description],
        id
      ]
    )

    redirect('/todos')
  end

  get '/todos/new' do
    erb :"todos/new"
  end

  post '/todos' do
  name = params[:title]
  description = params[:description]

  db = SQLite3::Database.new("db/sqlite.db")

  db.execute(
  "INSERT INTO todos (name, description) VALUES (?, ?)",
  [name, description]
  )
  redirect '/todos'
  end

  
  get '/todos/:id' do
    id = params[:id]
    db = SQLite3::Database.new("db/sqlite.db")
    db.results_as_hash = true
    @todo = db.execute("SELECT * FROM todos WHERE id = ?", id).first

    ap @todo

    erb :"todos/show"
  end
  
end


