/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Posts {
  readonly id: string;
  readonly title: string;
  readonly tags: readonly (string)[];
}

export interface PostsInsert {
  readonly title: string;
  readonly tags?: readonly (string)[];
}

export interface PostsUpdate {
  readonly title?: string;
  readonly tags?: readonly (string)[];
}

export interface Rows {
  readonly posts: Posts;
}

export interface Inserts {
  readonly posts: PostsInsert;
}

export interface Updates {
  readonly posts: PostsUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "posts",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "posts";
