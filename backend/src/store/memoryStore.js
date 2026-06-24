'use strict';

/**
 * Tiny in-memory store mimicking the slice of Mongoose we use.
 * Lets the API run with zero infrastructure for demos / competitions.
 */

const { randomUUID } = require('crypto');

const collections = {
  scans: [],
  appanalyses: [],
  threats: [],
  articles: [],
};

function clone(doc) {
  return JSON.parse(JSON.stringify(doc));
}

function create(name, doc) {
  const record = {
    _id: randomUUID(),
    ...doc,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  };
  collections[name].push(record);
  return clone(record);
}

function find(name, predicate = () => true) {
  return collections[name].filter(predicate).map(clone);
}

function findById(name, id) {
  const found = collections[name].find((d) => d._id === id);
  return found ? clone(found) : null;
}

function updateById(name, id, patch) {
  const doc = collections[name].find((d) => d._id === id);
  if (!doc) return null;
  Object.assign(doc, patch, { updatedAt: new Date().toISOString() });
  return clone(doc);
}

function count(name, predicate = () => true) {
  return collections[name].filter(predicate).length;
}

function upsertBySlug(name, doc) {
  const existing = collections[name].find((d) => d.slug === doc.slug);
  if (existing) {
    Object.assign(existing, doc, { updatedAt: new Date().toISOString() });
    return clone(existing);
  }
  return create(name, doc);
}

function clear(name) {
  collections[name] = [];
}

module.exports = { create, find, findById, updateById, count, upsertBySlug, clear };
