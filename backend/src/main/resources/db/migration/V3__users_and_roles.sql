-- Users, roles and the join table between them.
-- A guest is simply a visitor without an account, so there is no guest role.

CREATE TYPE account_status AS ENUM ('active', 'limited', 'suspended', 'deactivated');

CREATE TABLE users (
    user_id        bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username       varchar(50)    NOT NULL,
    email          varchar(255)   NOT NULL,
    password_hash  varchar(255)   NOT NULL,
    account_status account_status NOT NULL DEFAULT 'active',
    created_at     timestamptz    NOT NULL DEFAULT now(),
    CONSTRAINT users_username_unique UNIQUE (username),
    CONSTRAINT users_username_format CHECK (username ~ '^[A-Za-z0-9_.]{3,50}$'),
    CONSTRAINT users_email_format CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    CONSTRAINT users_password_hash_not_blank CHECK (length(password_hash) > 0)
);

-- Email addresses are unique regardless of letter case.
CREATE UNIQUE INDEX users_email_lower_unique ON users (lower(email));

CREATE TABLE roles (
    role_id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_name varchar(50) NOT NULL,
    CONSTRAINT roles_role_name_unique UNIQUE (role_name),
    CONSTRAINT roles_role_name_format CHECK (role_name ~ '^[A-Z_]+$')
);

-- Join table between users and roles with the time the role was granted.
CREATE TABLE user_roles (
    user_id    bigint      NOT NULL
        REFERENCES users (user_id) ON DELETE CASCADE,
    role_id    bigint      NOT NULL
        REFERENCES roles (role_id) ON DELETE CASCADE,
    granted_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, role_id)
);

CREATE INDEX user_roles_role_id_idx ON user_roles (role_id);

-- Roles used by the application.
INSERT INTO roles (role_name) VALUES
    ('USER'),
    ('MODERATOR'),
    ('ADMIN');
