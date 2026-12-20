
from loading.load import carregar_csv
from monitoring.raw_logger import (
    iniciar_carga_raw,
    finalizar_carga_raw
)


def main() -> None:

    tabelas = [
        ("customers.csv", "customers"),
        ("geolocation.csv", "geolocation"),
        ("order_items.csv", "order_items"),
        ("order_payments.csv", "order_payments"),
        ("order_reviews.csv", "order_reviews"),
        ("orders.csv", "orders"),
        ("products.csv", "products"),
        ("sellers.csv", "sellers"),
        ("product_category_translation.csv", "product_category_translation")
    ]

    # Inicia o controle da carga
    id_carga, data_carga = iniciar_carga_raw()

    total_registros = 0

    try:

        for nome_arquivo, nome_tabela in tabelas:

            registros = carregar_csv(
                nome_arquivo,
                nome_tabela,
                id_carga,
                data_carga
            )

            total_registros += registros

        # Finaliza a carga com sucesso
        finalizar_carga_raw(
            id_carga,
            "Success",
            total_registros,
            "Carga RAW concluída com sucesso."
        )

        print("\nCarga RAW finalizada com sucesso.")
        print(f"ID da carga: {id_carga}")
        print(f"Total de registros: {total_registros}")

    except Exception as erro:

        # Registra a falha da execução
        try:
            finalizar_carga_raw(
                id_carga,
                "Falha",
                total_registros,
                str(erro)
            )

        except Exception as erro_log:
            print(
                f"Erro ao registrar a falha da carga: {erro_log}"
            )

        print(f"\nCarga RAW interrompida: {erro}")

        raise


if __name__ == "__main__":
    main()
