const headingTypes = ["atxHeading", "setextHeading"];

const listTypes = ["listOrdered", "listUnordered"];

const blockSeparatorTypes = [
  "blockQuotePrefix",
  "lineEnding",
  "lineEndingBlank",
  "linePrefix",
  "listItemIndent",
];

const isHeading = (token) => headingTypes.includes(token.type);

const isList = (token) => listTypes.includes(token.type);

const isBlockSeparator = (token) => blockSeparatorTypes.includes(token.type);

const siblingGroups = (tokens) => [
  tokens,
  ...tokens.flatMap((token) => siblingGroups(token.children)),
];

const nextBlock = (siblings, index) =>
  siblings.slice(index + 1).find((token) => !isBlockSeparator(token));

export default {
  names: ["no-list-immediately-after-heading"],
  description: "List immediately after heading",
  tags: ["headings", "ol", "ul"],
  parser: "micromark",
  function: (params, onError) => {
    siblingGroups(params.parsers.micromark.tokens)
      .flatMap((siblings) =>
        siblings
          .map((token, index) => ({ token, index }))
          .filter(({ token }) => isHeading(token))
          .map(({ index }) => nextBlock(siblings, index)),
      )
      .filter((block) => block && isList(block))
      .forEach((list) =>
        onError({
          lineNumber: list.startLine,
          context: params.lines[list.startLine - 1],
        }),
      );
  },
};
