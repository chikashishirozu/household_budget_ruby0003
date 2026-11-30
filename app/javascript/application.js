// Entry point for the importmap
import "@hotwired/turbo-rails"
import "@hotwired/stimulus"
import "controllers"
import "chartkick"
import Chart from "chart.js/auto"

// Chartkick に Chart.js を使うよう登録する
window.Chartkick.use(Chart)
