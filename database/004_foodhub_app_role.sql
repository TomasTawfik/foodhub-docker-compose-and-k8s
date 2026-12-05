\getenv foodhub_app_password DB_APP_PASSWORD

CREATE ROLE foodhub_app
  LOGIN
  NOSUPERUSER
  NOCREATEDB
  NOCREATEROLE
  NOREPLICATION
  PASSWORD :'foodhub_app_password';

\unset foodhub_app_password

GRANT CONNECT ON DATABASE foodhub TO foodhub_app;
GRANT USAGE ON SCHEMA public TO foodhub_app;
GRANT SELECT ON TABLE public.products TO foodhub_app;
GRANT SELECT, INSERT ON TABLE public.users, public.carts TO foodhub_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.cart_items TO foodhub_app;
GRANT SELECT, INSERT ON TABLE public.orders, public.order_items TO foodhub_app;
GRANT USAGE, SELECT ON SEQUENCE
  public.users_id_seq,
  public.carts_id_seq,
  public.cart_items_id_seq,
  public.orders_id_seq,
  public.order_items_id_seq
  TO foodhub_app;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO foodhub_app;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO foodhub_app;
