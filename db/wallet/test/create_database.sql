-- Create the integration-test database without changing the wallet database.
SELECT 'CREATE DATABASE wallet_test'
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'wallet_test')
\gexec
