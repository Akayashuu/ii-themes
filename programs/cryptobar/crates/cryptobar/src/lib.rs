//! cryptobar: cryptocurrency prices for your bar, terminal and desktop.
//!
//! The logic lives in this library; the binary only parses arguments and calls
//! into the commands. That keeps every module testable in isolation.

pub mod alerts;
pub mod app;
pub mod cli;
mod clock;
pub mod commands;
pub mod config;
pub mod config_edit;
mod files;
mod http;
pub mod model;
mod numeric;
pub mod onchain;
pub mod output;
pub mod paths;
pub mod portfolio;
pub mod render;
pub mod report;
pub mod source;
pub mod state;
pub mod ui;
pub mod waybar_signal;
