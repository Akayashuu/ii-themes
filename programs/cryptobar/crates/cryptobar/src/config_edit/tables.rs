use toml_edit::{ArrayOfTables, DocumentMut, Item, Table};

use super::error::EditError;

fn tables<'doc>(
    document: &'doc mut DocumentMut,
    key: &'static str,
) -> Result<&'doc mut ArrayOfTables, EditError> {
    let written = document.remove(key).unwrap_or_default();
    let is_empty = written.is_none() || written.as_array().is_some_and(toml_edit::Array::is_empty);
    let tables = if is_empty {
        ArrayOfTables::new()
    } else {
        written
            .into_array_of_tables()
            .map_err(|_other_shape| EditError::NotTables(key))?
    };
    document
        .entry(key)
        .or_insert(Item::ArrayOfTables(tables))
        .as_array_of_tables_mut()
        .ok_or(EditError::NotTables(key))
}

pub(super) fn push(
    document: &mut DocumentMut,
    key: &'static str,
    table: Table,
) -> Result<(), EditError> {
    tables(document, key)?.push(table);
    Ok(())
}

pub(super) fn remove(
    document: &mut DocumentMut,
    key: &'static str,
    index: usize,
) -> Result<(), EditError> {
    let tables = tables(document, key)?;
    if index >= tables.len() {
        return Err(EditError::NoTable { key, index });
    }
    tables.remove(index);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn document(raw: &str) -> DocumentMut {
        raw.parse().unwrap()
    }

    #[test]
    fn blocks_written_inline_survive_an_addition() {
        let mut document = document("wallets = [{ chain = \"bitcoin\" }]\n");
        push(&mut document, "wallets", Table::new()).unwrap();
        assert_eq!(tables(&mut document, "wallets").unwrap().len(), 2);
        assert!(document.to_string().contains("chain = \"bitcoin\""));
    }

    #[test]
    fn an_empty_list_receives_its_first_block() {
        let mut document = document("wallets = []\n");
        push(&mut document, "wallets", Table::new()).unwrap();
        assert_eq!(tables(&mut document, "wallets").unwrap().len(), 1);
    }

    #[test]
    fn another_shape_is_refused() {
        let mut document = document("wallets = 3\n");
        assert!(matches!(
            push(&mut document, "wallets", Table::new()),
            Err(EditError::NotTables("wallets"))
        ));
    }

    #[test]
    fn an_index_out_of_the_list_is_refused() {
        assert!(matches!(
            remove(&mut document(""), "wallets", 0),
            Err(EditError::NoTable { index: 0, .. })
        ));
    }
}
