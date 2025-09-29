//
//  PersonView.swift
//  Movies
//
//  Created by Anna Baidakova on 20/09/2025.
//

import SwiftUI

private enum PaddingConstant {
    static let defaultVerticalSpacing: CGFloat = 16
    static let minVerticalSpacing: CGFloat = 4
    static let defaultHorizontalSpacing: CGFloat = 16
    static let bigHorizontalSpacing: CGFloat = 22
    static let lazyStackViewSpacing: CGFloat = 12
    static let zeroSpacing: CGFloat = 0
}

struct PersonView: View {
    @StateObject var viewModel: PersonViewModel
    
    init(id: Int) {
        _viewModel = StateObject(wrappedValue: PersonViewModel(id: id))
    }
    
    init(viewModel: PersonViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ScrollView {
            if let person = viewModel.person {
                personDetailSection(person: person)
                
            } else {
                ProgressView()
            }
            knownForSection
            actingSection
        }
        .task {
            await viewModel.loadAllContent()
        }
        .navigationTitle(viewModel.person?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    @ViewBuilder
    private func personDetailSection(person: PersonResponse) -> some View {
        HStack(alignment: .top, spacing: PaddingConstant.defaultHorizontalSpacing) {
            AsyncImage(url: person.profileURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 121, height: 168)
                } else {
                    ZStack {
                        Rectangle().fill(Color.gray.opacity(0.3))
                        Image(systemName: "person.fill").foregroundColor(.white)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: PaddingConstant.minVerticalSpacing) {
                Text(person.name)
                    .font(.custom("OpenSans-SemiBold", size: 18))
                    .foregroundStyle(.prussianBlue)
                    .lineLimit(2)
                    .padding(.top, -10)
                
                Text(person.knownForDepartment)
                    .font(.custom("OpenSans-Light", size: 14))
                    .foregroundStyle(.prussianBlue)
                
                Text(person.biography)
                    .font(.custom("OpenSans-Regular", size: 14))
                    .foregroundStyle(.marengo)
                
            }
        }
        .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
        .padding(.top, PaddingConstant.defaultVerticalSpacing)
        .frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    private var knownForSection: some View {
        VStack(alignment: .leading, spacing: PaddingConstant.defaultVerticalSpacing) {
            Text("Known For")
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.prussianBlue)
            
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(alignment: .top, spacing: PaddingConstant.lazyStackViewSpacing) {
                            ForEach(viewModel.knownForItems, id: \.id) { item in
                                NavigationLink(destination: DetailView(item: item)) {
                                    ListItemView(item: item)
                                }
                            }
                        }
                    }
        }
        .padding(.leading, PaddingConstant.defaultVerticalSpacing)
        .frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    private var actingSection: some View {
        VStack(alignment: .leading) {
            Text("Acting")
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.prussianBlue)
            
            LazyVStack(alignment: .leading, spacing: PaddingConstant.lazyStackViewSpacing) {
                ForEach(viewModel.actingItems) { item in
                    ActingRowView(item: item)
                }
            }
        }
        .padding(.leading, PaddingConstant.defaultVerticalSpacing)
        
    }
}

private struct ActingRowView: View {
    let item: ListItem
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: PaddingConstant.bigHorizontalSpacing) {
                imageSection
                
                VStack {
                    titleAndYearSection
                    roleSection
                }
                
                Spacer()
            }
            .frame(height: 52)
            
            Divider()
        }
    }
    
    @ViewBuilder
    private var imageSection: some View {
        AsyncImage(url: item.posterURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle().fill(Color.gray.opacity(0.3))
            }
        }
        .padding(.leading, PaddingConstant.defaultVerticalSpacing)
        .frame(width: 32, height: 48)
    }
    
    @ViewBuilder
    private var titleAndYearSection: some View {
        NavigationLink(destination: DetailView(item: item)) {
            VStack(alignment: .leading) {
                HStack(spacing: PaddingConstant.zeroSpacing) {
                    Text(item.displayName)
                        .font(.custom("OpenSans-SemiBold", size: 14))
                        .foregroundColor(.prussianBlue)
                    
                    Text(" | \(item.yearText)")
                        .font(.custom("OpenSans-Regular", size: 14))
                        .foregroundStyle(.graniteGray)
                    
                    Spacer()
                }
            }
        }
    }
    
    @ViewBuilder
    private var roleSection: some View {
        HStack(spacing: PaddingConstant.zeroSpacing) {
            Text("as ")
                .font(.custom("OpenSans-Regular", size: 14))
                .foregroundStyle(.graniteGray)
            
            Text(item.displayCharacter)
                .font(.custom("OpenSans-Regular", size: 14))
                .foregroundColor(.prussianBlue)
            
            Spacer()
        }
    }
}

#Preview {
    NavigationView {
        PersonView(viewModel: PersonViewModel.mock)
    }
}
