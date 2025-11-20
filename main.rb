# Classes
class GameOptions
  attr_reader :moves, :wins, :messages

  def initialize(moves:, wins:, messages:)
    @moves = moves
    @wins = wins
    @messages = messages
  end

  module Presets
    def self.english
      {
        moves: Set[:rock, :paper, :scissors],
        wins: {
          rock: Set[:scissors],
          paper: Set[:rock],
          scissors: Set[:paper]
        },
        messages: {
          invalid_option: "Invalid option!",
          ask_move: "Choose a move (or 'exit'): ",
          invalid_move: "Invalid move!",
          goodbye: "Bye!",
          result: {
            win: "You win!",
            lose: "You lose!",
            tie: "Tie!",
            full: "You: %{player}, Computer: %{computer}, Result: %{result}"
          },
          history_entry: "%{index}. You: %{player}, Computer: %{computer}, Result: %{result}",
          confirm_clear_history: "Are you sure you want to clear the history? (y/n): ",
          history_cleared: "History cleared.",
          pause_prompt: "\nPress ENTER to continue...",
          menu_play: "Play",
          menu_show_history: "Show history",
          menu_clear_history: "Clear history",
          menu_exit: "Exit",
          menu_prompt: "> ",
          yes: "y"
        }
      }
    end
  end
end

class GameHistory
  attr_reader :entries

  def initialize(entries = [])
    @entries = entries
  end

  def add(player, computer, result)
    @entries << {player:, computer:, result:}
  end

  def clear
    @entries.clear
  end
end

# Modules
module GameLogic
  def self.valid_move?(move, game_options)
    game_options.moves.include?(move)
  end

  def self.computer_move(game_options)
    game_options.moves.to_a.sample
  end

  def self.wins(player1, player2, game_options)
    game_options.wins[player1].include?(player2)
  end

  def self.result(player, computer, game_options)
    if wins(player, computer, game_options)
      :win
    elsif wins(computer, player, game_options)
      :lose
    else
      :tie
    end
  end
end

module GameUI
  def self.ask_move(game_options)
    print game_options.messages[:ask_move]
    gets.chomp.downcase.to_sym
  end

  def self.ask_valid_move(game_logic, game_options)
    loop do
      move = ask_move(game_options)
      return move if move == :exit
      return move if game_logic.valid_move?(move, game_options)

      show_invalid_move(game_options)
    end
  end

  def self.show_invalid_move(game_options)
    puts game_options.messages[:invalid_move]
  end

  def self.show_goodbye(game_options)
    puts game_options.messages[:goodbye]
  end

  def self.show_result(player, computer, result, game_options)
    text = game_options.messages[:result][:full] % {
      player: player,
      computer: computer,
      result: game_options.messages[:result][result]
    }
    puts text
  end

  def self.menu(game_options)
    puts <<~MENU
      1. #{game_options.messages[:menu_play]}
      2. #{game_options.messages[:menu_show_history]}
      3. #{game_options.messages[:menu_clear_history]}
      4. #{game_options.messages[:menu_exit]}
    MENU
    print game_options.messages[:menu_prompt]
    gets.chomp.to_i
  end

  def self.show_invalid_option(game_options)
    puts game_options.messages[:invalid_option]
  end

  def self.clear
    system("clear") || system("cls")
  end

  def self.pause(game_options)
    puts game_options.messages[:pause_prompt]
    gets
  end

  def self.show_history(game_history, game_options)
    clear
    puts history_to_s(game_history, game_options)
    pause(game_options)
  end

  def self.clear_history(game_history, game_options)
    print game_options.messages[:confirm_clear_history]
    answer = gets.chomp.downcase
    return unless answer == game_options.messages[:yes]

    game_history.clear
    print game_options.messages[:history_cleared]
  end

  def self.history_to_s(game_history, game_options)
    game_history.entries.map.with_index(1) do |e, i|
      game_options.messages[:history_entry] % {
        index: i,
        player: e[:player],
        computer: e[:computer],
        result: e[:result]
      }
    end.join("\n")
  end
end

module Game
  def self.main(
    game_logic = GameLogic,
    game_ui = GameUI,
    game_options = GameOptions.new(**GameOptions::Presets.english),
    game_history = GameHistory.new
  )
    loop do
      choice = game_ui.menu(game_options)
      case choice
      when 1
        play(game_logic, game_ui, game_options, game_history)
      when 2
        game_ui.show_history(game_history, game_options)
      when 3
        game_ui.clear_history(game_history, game_options)
      when 4
        game_ui.show_goodbye(game_options)
        break
      else
        game_ui.show_invalid_option(game_options)
      end
    end
  end

  def self.play(game_logic, game_ui, game_options, game_history)
    loop do
      status = turn(game_logic, game_ui, game_options, game_history)
      break if status == :exit

      game_ui.pause(game_options)
      game_ui.clear
    end
  end

  def self.turn(game_logic, game_ui, game_options, game_history)
    player = game_ui.ask_valid_move(game_logic, game_options)
    return :exit if player == :exit

    computer = game_logic.computer_move(game_options)
    result = game_logic.result(player, computer, game_options)
    game_ui.show_result(player, computer, result, game_options)
    game_history.add(player, computer, result)
    :continue
  end
end

if __FILE__ == $0
  Game.main
end
