import {gql} from '@apollo/client/core';

export default gql`
  mutation ProjectUpdate(
    $projectId: ID!
    $name: String!
    $mainColor: String!
    $logo: String
    $fontFamily: ProjectFontFamily
    $isFileOperationsLocked: Boolean
  ) {
    updateProject(
      id: $projectId
      name: $name
      mainColor: $mainColor
      logo: $logo
      fontFamily: $fontFamily
      isFileOperationsLocked: $isFileOperationsLocked
    ) {
      project {
        id
        name
        fontFamily
        isFileOperationsLocked
      }

      errors
    }
  }
`;
