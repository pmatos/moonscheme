// reader.mbt - Scheme S-expression parser

enum Token {
  LParen
  RParen
  Quote
  Quasiquote
  Unquote
  UnquoteSplicing
  Dot
  Bool(Bool)
  Number(SchemeNumber)
  Char(Char)
  String(String)
  Symbol(String)
  EOF
}

struct Lexer {
  input : String
  mut pos : Int
  mut line : Int
  mut col : Int
}

fn Lexer::new(input : String) -> Lexer {
  { input, pos: 0, line: 1, col: 1 }
}

fn Lexer::peek(self : Lexer) -> Char? {
  if self.pos >= self.input.length() {
    None
  } else {
    self.input[self.pos].to_char()
  }
}

fn Lexer::advance(self : Lexer) -> Unit {
  if self.pos < self.input.length() {
    match self.input[self.pos].to_char() {
      Some('\n') => {
        self.line = self.line + 1
        self.col = 1
      }
      _ => self.col = self.col + 1
    }
    self.pos = self.pos + 1
  }
}

fn Lexer::skip_whitespace(self : Lexer) -> Unit {
  let mut done = false
  while not(done) {
    match self.peek() {
      Some(' ') | Some('\n') | Some('\t') | Some('\r') => self.advance()
      _ => done = true
    }
  }
}

fn Lexer::skip_comment(self : Lexer) -> Unit {
  let mut done = false
  while not(done) {
    match self.peek() {
      Some('\n') | None => done = true
      _ => self.advance()
    }
  }
}

fn is_delimiter(c : Char) -> Bool {
  c == '(' || c == ')' || c == '"' || c == ';' || c == ' ' ||
  c == '\n' || c == '\t' || c == '\r'
}

fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

fn is_alpha(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

fn is_symbol_char(c : Char) -> Bool {
  is_alpha(c) || is_digit(c) || c == '+' || c == '-' || c == '*' ||
  c == '/' || c == '=' || c == '<' || c == '>' || c == '!' || c == '?' ||
  c == '_' || c == ':' || c == '.' || c == '%' || c == '&' || c == '$' ||
  c == '^' || c == '~' || c == '@'
}

fn Lexer::read_number(self : Lexer) -> Token {
  let mut num_str = ""
  let mut has_dot = false

  if self.peek() == Some('-') {
    num_str = num_str + "-"
    self.advance()
  } else if self.peek() == Some('+') {
    num_str = num_str + "+"
    self.advance()
  }

  let mut done = false
  while not(done) {
    match self.peek() {
      Some(c) => {
        if is_digit(c) {
          num_str = num_str + c.to_string()
          self.advance()
        } else if c == '.' && not(has_dot) {
          has_dot = true
          num_str = num_str + "."
          self.advance()
        } else if is_delimiter(c) {
          done = true
        } else {
          done = true
        }
      }
      None => done = true
    }
  }

  if has_dot {
    try {
      Token::Number(SchemeNumber::Real(@strconv.parse_double(num_str)))
    } catch {
      _ => Token::Symbol(num_str)
    }
  } else {
    try {
      Token::Number(SchemeNumber::Integer(@strconv.parse_int(num_str)))
    } catch {
      _ => Token::Symbol(num_str)
    }
  }
}

fn Lexer::read_string(self : Lexer) -> Token {
  self.advance()
  let mut result = ""
  let mut done = false

  while not(done) {
    match self.peek() {
      Some('"') => {
        self.advance()
        done = true
      }
      Some('\\') => {
        self.advance()
        match self.peek() {
          Some('n') => {
            result = result + "\n"
            self.advance()
          }
          Some('t') => {
            result = result + "\t"
            self.advance()
          }
          Some('r') => {
            result = result + "\r"
            self.advance()
          }
          Some('\\') => {
            result = result + "\\"
            self.advance()
          }
          Some('"') => {
            result = result + "\""
            self.advance()
          }
          Some(c) => {
            result = result + c.to_string()
            self.advance()
          }
          None => done = true
        }
      }
      Some(c) => {
        result = result + c.to_string()
        self.advance()
      }
      None => done = true
    }
  }

  Token::String(result)
}

fn Lexer::read_char(self : Lexer) -> Token {
  self.advance()
  self.advance()

  match self.peek() {
    None => Token::Char(' ')
    Some(c) => {
      let mut char_name = c.to_string()
      self.advance()

      let mut done = false
      while not(done) {
        match self.peek() {
          Some(ch) => {
            if is_delimiter(ch) {
              done = true
            } else {
              char_name = char_name + ch.to_string()
              self.advance()
            }
          }
          None => done = true
        }
      }

      if char_name == "newline" {
        Token::Char('\n')
      } else if char_name == "space" {
        Token::Char(' ')
      } else if char_name == "tab" {
        Token::Char('\t')
      } else if char_name == "return" {
        Token::Char('\r')
      } else if char_name.length() == 1 {
        match char_name[0].to_char() {
          Some(ch) => Token::Char(ch)
          None => Token::Char(' ')
        }
      } else {
        Token::Char(' ')
      }
    }
  }
}

fn Lexer::read_symbol(self : Lexer) -> Token {
  let mut sym = ""

  let mut done = false
  while not(done) {
    match self.peek() {
      Some(c) => {
        if is_symbol_char(c) {
          sym = sym + c.to_string()
          self.advance()
        } else if is_delimiter(c) {
          done = true
        } else {
          sym = sym + c.to_string()
          self.advance()
        }
      }
      None => done = true
    }
  }

  if sym == "#t" || sym == "#true" {
    Token::Bool(true)
  } else if sym == "#f" || sym == "#false" {
    Token::Bool(false)
  } else {
    Token::Symbol(sym)
  }
}

pub fn Lexer::next_token(self : Lexer) -> Token {
  self.skip_whitespace()

  match self.peek() {
    None => Token::EOF
    Some(';') => {
      self.skip_comment()
      self.next_token()
    }
    Some('(') => {
      self.advance()
      Token::LParen
    }
    Some(')') => {
      self.advance()
      Token::RParen
    }
    Some('\'') => {
      self.advance()
      Token::Quote
    }
    Some('`') => {
      self.advance()
      Token::Quasiquote
    }
    Some(',') => {
      self.advance()
      if self.peek() == Some('@') {
        self.advance()
        Token::UnquoteSplicing
      } else {
        Token::Unquote
      }
    }
    Some('"') => self.read_string()
    Some('#') => {
      let next_char = if self.pos + 1 < self.input.length() {
        self.input[self.pos + 1].to_char()
      } else {
        None
      }
      if next_char == Some('\\') {
        self.read_char()
      } else {
        self.read_symbol()
      }
    }
    Some(c) => {
      if is_digit(c) || c == '-' || c == '+' {
        let next_pos = self.pos + 1
        if c == '-' || c == '+' {
          let next_char = if next_pos < self.input.length() {
            self.input[next_pos].to_char()
          } else {
            None
          }
          match next_char {
            Some(nc) => {
              if is_digit(nc) {
                self.read_number()
              } else {
                self.read_symbol()
              }
            }
            None => self.read_symbol()
          }
        } else {
          self.read_number()
        }
      } else if c == '.' {
        let next_pos = self.pos + 1
        let next_char = if next_pos < self.input.length() {
          self.input[next_pos].to_char()
        } else {
          None
        }
        match next_char {
          Some(nc) => {
            if is_delimiter(nc) {
              self.advance()
              Token::Dot
            } else {
              self.read_symbol()
            }
          }
          None => {
            self.advance()
            Token::Dot
          }
        }
      } else {
        self.read_symbol()
      }
    }
  }
}

struct Parser {
  lexer : Lexer
  mut current : Token
}

fn Parser::new(input : String) -> Parser {
  let lexer = Lexer::new(input)
  let current = lexer.next_token()
  { lexer, current }
}

fn Parser::advance(self : Parser) -> Unit {
  self.current = self.lexer.next_token()
}

fn Parser::parse_expr(self : Parser) -> SchemeValue {
  match self.current {
    Token::EOF => Nil
    Token::Bool(b) => {
      self.advance()
      Boolean(b)
    }
    Token::Number(n) => {
      self.advance()
      Number(n)
    }
    Token::Char(c) => {
      self.advance()
      Char(c)
    }
    Token::String(s) => {
      self.advance()
      String(s)
    }
    Token::Symbol(s) => {
      self.advance()
      Symbol(s)
    }
    Token::Quote => {
      self.advance()
      let quoted = self.parse_expr()
      list([Symbol("quote"), quoted])
    }
    Token::Quasiquote => {
      self.advance()
      let quoted = self.parse_expr()
      list([Symbol("quasiquote"), quoted])
    }
    Token::Unquote => {
      self.advance()
      let unquoted = self.parse_expr()
      list([Symbol("unquote"), unquoted])
    }
    Token::UnquoteSplicing => {
      self.advance()
      let unquoted = self.parse_expr()
      list([Symbol("unquote-splicing"), unquoted])
    }
    Token::LParen => {
      self.advance()
      self.parse_list()
    }
    Token::RParen => {
      self.advance()
      Nil
    }
    Token::Dot => {
      self.advance()
      Nil
    }
  }
}

fn Parser::parse_list(self : Parser) -> SchemeValue {
  match self.current {
    Token::RParen => {
      self.advance()
      Nil
    }
    Token::EOF => Nil
    _ => {
      let first = self.parse_expr()
      match self.current {
        Token::Dot => {
          self.advance()
          let rest = self.parse_expr()
          match self.current {
            Token::RParen => self.advance()
            _ => ()
          }
          cons(first, rest)
        }
        Token::RParen => {
          self.advance()
          cons(first, Nil)
        }
        _ => {
          let rest = self.parse_list()
          cons(first, rest)
        }
      }
    }
  }
}

pub fn read_expr(input : String) -> SchemeValue {
  let parser = Parser::new(input)
  parser.parse_expr()
}

pub fn read_all(input : String) -> Array[SchemeValue] {
  let parser = Parser::new(input)
  let results : Array[SchemeValue] = []
  let mut done = false

  while not(done) {
    match parser.current {
      Token::EOF => done = true
      _ => results.push(parser.parse_expr())
    }
  }

  results
}
