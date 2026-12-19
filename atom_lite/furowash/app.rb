require "gpio"
require "rmt"
require "net/http"

LED_PIN = 27
BUTTON_PIN = 39

WHITE = [16, 16, 16]
RED   = [ 0, 16,  0]
AMBER = [ 6, 16,  0]

$button = GPIO.new(BUTTON_PIN, GPIO::IN)
$rmt = RMT.new(LED_PIN, t0h_ns: 350, t0l_ns: 800, t1h_ns: 700, t1l_ns: 600, reset_ns: 60000)

def light_led(color)
  $rmt.write(color)
end

def ensure_wifi!(max_retries = 6, retry_interval = 5000)
  return true if Network::WiFi.link_connected?

  light_led(RED)
  tries = 0
  while tries < max_retries
    sleep_ms retry_interval

    if Network::WiFi.link_connected?
      light_led(WHITE)
      return true
    end
    tries += 1
  end

  Watchdog.reboot(0)
end

def notify
  http = Net::HTTP.new("n8n.monochrome.jp", 443)
  http.use_ssl = true
  http.verify_mode = 0
  res = http.start do |h|
    h.post("/webhook/furowash", "", { "Content-Type" => "application/json" })
  end
rescue => e
  puts "error: #{e.class}: #{e.message}"
end


$last_button_state = false

def button_pressed?
  new_state = $button.low?
  if new_state && !$last_button_state
    pressed = true
  else
    pressed = false
  end

  $last_button_state = new_state
  pressed
end

light_led(WHITE)
pressed = false

while true
  ensure_wifi!

  notify if button_pressed?

  sleep_ms 50
end
