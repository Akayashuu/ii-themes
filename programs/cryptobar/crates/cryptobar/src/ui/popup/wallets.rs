use std::rc::Rc;

use gtk4::prelude::*;
use gtk4::{Box as GtkBox, DropDown, Entry, Label, Orientation};

use super::model::{Ctx, Model};
use super::widgets::{
    add_button, amount, dot, dropdown, entry, picked, remove_button, text, wide_row,
};
use crate::model::Quote;
use crate::onchain::{self, Balance, Chain, Wallet};
use crate::render::format::{MISSING, PriceFormat, quantity};

const HELP: &str = "Paste the public address of your wallet, the one you hand out to receive \
                    funds (Ledger Live: \"Receive\"). cryptobar reads the balance from the chain, \
                    and can never spend. A private key or a recovery phrase is rejected and never \
                    written to disk.";

#[derive(Clone)]
struct WalletForm {
    chain: DropDown,
    address: Entry,
    label: Entry,
}

impl WalletForm {
    fn new() -> Self {
        let symbols: Vec<String> = Chain::ALL
            .iter()
            .map(|chain| chain.symbol().to_owned())
            .collect();
        let form = Self {
            chain: dropdown(&symbols),
            address: entry("", -1),
            label: entry("name, e.g. Ledger", 10),
        };
        form.address.set_hexpand(true);
        form.show_expected_address();
        form
    }

    fn picked_chain(&self) -> Option<Chain> {
        picked(&self.chain, Chain::ALL).copied()
    }

    fn show_expected_address(&self) {
        self.address
            .set_placeholder_text(self.picked_chain().map(expected_address));
    }

    fn wallet(&self) -> Option<Wallet> {
        let label = self.label.text().trim().to_owned();
        Some(Wallet {
            chain: self.picked_chain()?,
            address: self.address.text().trim().to_owned(),
            label: (!label.is_empty()).then_some(label),
            enabled: true,
        })
    }

    fn row(&self) -> GtkBox {
        let row = GtkBox::new(Orientation::Horizontal, 8);
        row.append(&self.chain);
        row.append(&self.address);
        row.append(&self.label);
        row
    }
}

impl Ctx {
    pub(super) fn wallets_section(self: &Rc<Self>, model: &Model, format: PriceFormat) -> GtkBox {
        let help = text(HELP, "muted");
        help.set_wrap(true);

        let section = GtkBox::new(Orientation::Vertical, 8);
        section.append(&text("WATCHED ADDRESSES", "subtitle"));
        section.append(&help);
        for (index, wallet) in model.app.config.wallets.iter().enumerate() {
            let row = wallet_row(wallet, &model.balances, &model.quotes, format);
            row.append(&self.stop_following_button(index));
            section.append(&row);
        }
        section.append(&self.wallet_form());
        section
    }

    fn stop_following_button(self: &Rc<Self>, index: usize) -> gtk4::Button {
        let ctx = Rc::clone(self);
        remove_button("Stop watching this address", move || {
            let written = ctx.app().editor().remove_wallet(index);
            ctx.adopt(written, "address removed");
        })
    }

    fn wallet_form(self: &Rc<Self>) -> GtkBox {
        let form = WalletForm::new();
        let hinted = form.clone();
        form.chain
            .connect_selected_notify(move |_| hinted.show_expected_address());

        let row = form.row();
        let ctx = Rc::clone(self);
        row.append(&add_button("Watch", move || {
            if let Some(wallet) = form.wallet() {
                let written = ctx.app().editor().add_wallet(&wallet);
                ctx.adopt(written, "address watched, reading the balance…");
            }
        }));
        row
    }
}

fn expected_address(chain: Chain) -> &'static str {
    match chain {
        Chain::Bitcoin => "bc1… or 1… or 3…",
        Chain::Ethereum => "0x…",
        Chain::Solana => "Solana address, e.g. 9xQe…",
    }
}

fn wallet_row(
    wallet: &Wallet,
    balances: &[Balance],
    quotes: &[Quote],
    format: PriceFormat,
) -> GtkBox {
    let balance = balances
        .iter()
        .find(|balance| balance.address == wallet.address);
    let value = quotes
        .iter()
        .find(|quote| quote.id == wallet.chain.coin())
        .zip(balance)
        .map(|(quote, balance)| quote.price * balance.amount);

    let row = wide_row();
    row.append(&dot(wallet.chain.symbol()));
    row.append(&names(wallet));
    row.append(&amounts(
        &held_caption(wallet, balance),
        &value.map_or_else(|| MISSING.to_owned(), |value| format.price(value)),
    ));
    row
}

fn held_caption(wallet: &Wallet, balance: Option<&Balance>) -> String {
    match balance {
        Some(balance) => format!("{} {}", quantity(balance.amount), wallet.chain.symbol()),
        None if wallet.enabled => "reading…".to_owned(),
        None => "disabled".to_owned(),
    }
}

fn names(wallet: &Wallet) -> GtkBox {
    let title = Label::new(Some(&wallet.title()));
    title.set_xalign(0.0);
    let names = GtkBox::new(Orientation::Vertical, 0);
    names.set_hexpand(true);
    names.append(&title);
    names.append(&text(&onchain::shorten(&wallet.address), "mono"));
    names
}

fn amounts(held: &str, value: &str) -> GtkBox {
    let value = amount(value);
    value.add_css_class("muted");
    let amounts = GtkBox::new(Orientation::Vertical, 0);
    amounts.append(&amount(held));
    amounts.append(&value);
    amounts
}
