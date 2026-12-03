CREATE TYPE "movement_kind" AS ENUM (
	'borrow',
	'return',
	'transfer',
	'add',
	'remove'
);

CREATE TABLE IF NOT EXISTS "users" (
	"id" SERIAL,
	"name" TEXT NOT NULL,
	"username" TEXT NOT NULL UNIQUE,
	"password_hash" TEXT NOT NULL,
	"role" TEXT NOT NULL DEFAULT 'user',
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "components" (
	"id" SERIAL,
	"name" TEXT NOT NULL,
	"part_number" TEXT,
	"description" TEXT,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "stock" (
	"id" SERIAL,
	"component_id" INTEGER NOT NULL,
	"owner_id" INTEGER NOT NULL,
	"location" TEXT,
	"qty" INTEGER NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "movements" (
	"id" SERIAL,
	"ts" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	"kind" movement_kind NOT NULL,
	"component_id" INTEGER NOT NULL,
	"holder_id" INTEGER NOT NULL,
	"location" TEXT,
	"qty" INTEGER NOT NULL,
	"note" TEXT,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "order_items" (
	"id" SERIAL,
	"component_id" INTEGER NOT NULL,
	"qty" INTEGER NOT NULL,
	"unit_cost" NUMERIC(10,2),
	"supplier" TEXT,
	"note" TEXT,
	"status" TEXT NOT NULL DEFAULT 'cart',
	"created_at" TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	"created_by" INTEGER NOT NULL,
	"ordered_at" TIMESTAMPTZ,
	"received_at" TIMESTAMPTZ,
	PRIMARY KEY("id")
);

ALTER TABLE "stock"
ADD FOREIGN KEY("component_id") REFERENCES "components"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "stock"
ADD FOREIGN KEY("owner_id") REFERENCES "users"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "movements"
ADD FOREIGN KEY("component_id") REFERENCES "components"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "movements"
ADD FOREIGN KEY("holder_id") REFERENCES "users"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "order_items"
ADD FOREIGN KEY("component_id") REFERENCES "components"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "order_items"
ADD FOREIGN KEY("created_by") REFERENCES "users"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;