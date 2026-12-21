const listTypes = ["listOrdered", "listUnordered"];

const isList = (token) => listTypes.includes(token.type);

const flatten = (tokens) =>
  tokens.flatMap((token) => [token, ...flatten(token.children)]);

const hasListAncestor = (token) => {
  for (let ancestor = token.parent; ancestor; ancestor = ancestor.parent) {
    if (isList(ancestor)) {
      return true;
    }
  }
  return false;
};

export default {
  names: ["no-nested-list"],
  description: "Nested list",
  tags: ["ol", "ul"],
  parser: "micromark",
  function: (params, onError) => {
    flatten(params.parsers.micromark.tokens)
      .filter(isList)
      .filter(hasListAncestor)
      .forEach((list) =>
        onError({
          lineNumber: list.startLine,
          context: params.lines[list.startLine - 1],
        }),
      );
  },
};
